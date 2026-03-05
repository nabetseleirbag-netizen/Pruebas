-- CIDFAE Mission Tasks - PostgreSQL schema
-- Includes: RBAC/ABAC attributes, versioning (OCC), immutable audit log with hash chaining.

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TYPE clearance_level AS ENUM ('PUBLIC', 'INTERNAL', 'RESTRICTED', 'SECRET');
CREATE TYPE task_status AS ENUM ('TODO', 'IN_PROGRESS', 'BLOCKED', 'DONE', 'CANCELLED');
CREATE TYPE work_order_status AS ENUM ('PLANNED', 'ACTIVE', 'CLOSED', 'CANCELLED');

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    keycloak_sub VARCHAR(128) UNIQUE NOT NULL,
    username VARCHAR(80) UNIQUE NOT NULL,
    full_name VARCHAR(160) NOT NULL,
    email VARCHAR(160),
    role VARCHAR(40) NOT NULL,
    department_id UUID,
    unit VARCHAR(80),
    clearance clearance_level NOT NULL DEFAULT 'INTERNAL',
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE departments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(40) UNIQUE NOT NULL,
    name VARCHAR(120) NOT NULL,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    version INT NOT NULL DEFAULT 1
);

ALTER TABLE users
    ADD CONSTRAINT fk_users_department FOREIGN KEY (department_id) REFERENCES departments(id);

CREATE TABLE projects (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(40) UNIQUE NOT NULL,
    name VARCHAR(160) NOT NULL,
    description TEXT,
    department_id UUID NOT NULL REFERENCES departments(id),
    classification clearance_level NOT NULL DEFAULT 'INTERNAL',
    created_by UUID NOT NULL REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    version INT NOT NULL DEFAULT 1
);

CREATE TABLE project_members (
    project_id UUID NOT NULL REFERENCES projects(id),
    user_id UUID NOT NULL REFERENCES users(id),
    membership_role VARCHAR(40) NOT NULL,
    PRIMARY KEY (project_id, user_id)
);

CREATE TABLE work_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id UUID NOT NULL REFERENCES projects(id),
    code VARCHAR(60) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    objective TEXT,
    week_start DATE NOT NULL,
    week_end DATE NOT NULL,
    status work_order_status NOT NULL DEFAULT 'PLANNED',
    classification clearance_level NOT NULL DEFAULT 'INTERNAL',
    unit VARCHAR(80),
    created_by UUID NOT NULL REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    version INT NOT NULL DEFAULT 1
);

CREATE TABLE tasks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    work_order_id UUID NOT NULL REFERENCES work_orders(id),
    project_id UUID NOT NULL REFERENCES projects(id),
    title VARCHAR(200) NOT NULL,
    description TEXT,
    assignee_id UUID REFERENCES users(id),
    due_at TIMESTAMPTZ,
    status task_status NOT NULL DEFAULT 'TODO',
    priority SMALLINT NOT NULL DEFAULT 3,
    classification clearance_level NOT NULL DEFAULT 'INTERNAL',
    unit VARCHAR(80),
    blocked_reason TEXT,
    created_by UUID NOT NULL REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    version INT NOT NULL DEFAULT 1
);

CREATE TABLE task_checklist_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    label VARCHAR(200) NOT NULL,
    is_done BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    version INT NOT NULL DEFAULT 1
);

CREATE TABLE comments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    author_id UUID NOT NULL REFERENCES users(id),
    body TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE time_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id),
    started_at TIMESTAMPTZ NOT NULL,
    ended_at TIMESTAMPTZ,
    minutes_spent INT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE evidences (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    uploaded_by UUID NOT NULL REFERENCES users(id),
    object_key VARCHAR(255) NOT NULL UNIQUE,
    bucket VARCHAR(80) NOT NULL,
    mime_type VARCHAR(120) NOT NULL,
    size_bytes BIGINT NOT NULL,
    sha256 CHAR(64) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    classification clearance_level NOT NULL DEFAULT 'INTERNAL'
);

-- Immutable append-only audit log with hash chain
CREATE TABLE audit_events (
    id BIGSERIAL PRIMARY KEY,
    event_uuid UUID NOT NULL DEFAULT uuid_generate_v4(),
    actor_user_id UUID REFERENCES users(id),
    actor_role VARCHAR(40),
    action VARCHAR(80) NOT NULL,
    entity_type VARCHAR(80) NOT NULL,
    entity_id UUID,
    request_id VARCHAR(100) NOT NULL,
    ip_addr INET,
    device_id VARCHAR(120),
    happened_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    before_data JSONB,
    after_data JSONB,
    diff_data JSONB,
    previous_hash CHAR(64),
    current_hash CHAR(64) NOT NULL,
    signature TEXT
);

CREATE UNIQUE INDEX ux_audit_event_uuid ON audit_events(event_uuid);
CREATE INDEX ix_tasks_assignee_status ON tasks(assignee_id, status);
CREATE INDEX ix_tasks_project_due ON tasks(project_id, due_at);
CREATE INDEX ix_work_orders_week ON work_orders(week_start, week_end);
CREATE INDEX ix_audit_entity ON audit_events(entity_type, entity_id);
CREATE INDEX ix_audit_request_id ON audit_events(request_id);

-- Safety trigger to block UPDATE/DELETE on audit_events
CREATE OR REPLACE FUNCTION protect_audit_events() RETURNS trigger AS $$
BEGIN
    RAISE EXCEPTION 'audit_events is append-only';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_audit_no_update
BEFORE UPDATE ON audit_events
FOR EACH ROW EXECUTE FUNCTION protect_audit_events();

CREATE TRIGGER trg_audit_no_delete
BEFORE DELETE ON audit_events
FOR EACH ROW EXECUTE FUNCTION protect_audit_events();

-- Example ABAC policy function (to be applied from service layer / RLS)
CREATE OR REPLACE FUNCTION can_user_view_task(p_user UUID, p_task UUID)
RETURNS BOOLEAN AS $$
DECLARE
    u users%ROWTYPE;
    t tasks%ROWTYPE;
    member_exists INT;
BEGIN
    SELECT * INTO u FROM users WHERE id = p_user;
    SELECT * INTO t FROM tasks WHERE id = p_task;

    IF u.role = 'ADMIN' OR u.role = 'DIRECTOR' THEN
        RETURN TRUE;
    END IF;

    IF t.assignee_id = u.id THEN
        RETURN TRUE;
    END IF;

    SELECT COUNT(*) INTO member_exists FROM project_members pm
    WHERE pm.project_id = t.project_id AND pm.user_id = u.id;

    IF u.role = 'JEFE_PROYECTO' AND member_exists > 0 THEN
        RETURN TRUE;
    END IF;

    IF u.role = 'JEFE_DEPTO' AND u.department_id = (
        SELECT department_id FROM projects WHERE id = t.project_id
    ) THEN
        RETURN TRUE;
    END IF;

    RETURN FALSE;
END;
$$ LANGUAGE plpgsql STABLE;
