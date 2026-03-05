# C4 - Nivel 2 (Contenedores)

```mermaid
C4Container
    title CIDFAE Mission Tasks - Container Diagram

    Person(tech, "Técnico")
    Person(jp, "Jefe de Proyecto")
    Person(admin, "Admin/Auditor")

    System_Boundary(app, "CIDFAE Mission Tasks") {
        Container(mobile, "Mobile App", "Flutter", "Offline-first, cola local, sync")
        Container(web, "Web Admin", "Next.js", "Administración, dashboards, reportes")

        Container(gw, "API Gateway + WAF", "Kong/Envoy + ModSecurity", "Rate limit, OWASP rules, token validation")

        Container(users, "Users Service", "NestJS", "Usuarios, perfiles técnicos")
        Container(dept, "Departments Service", "NestJS", "Estructura organizacional")
        Container(projects, "Projects Service", "NestJS", "Proyectos y membresías")
        Container(work, "WorkOrders/Tasks Service", "NestJS", "Órdenes, tareas, checklists, timelogs")
        Container(ev, "Evidence Service", "NestJS", "Adjuntos en MinIO, metadata")
        Container(notify, "Notifications Service", "NestJS", "Plantillas y envío push")
        Container(rep, "Reports Service", "NestJS", "KPIs semanales, export PDF/Excel")
        Container(audit, "Audit Service", "NestJS", "Append-only log + hash chain")
        Container(sync, "Sync Service", "NestJS", "Recepción de lotes offline y resolución de conflictos")

        ContainerDb(pg, "PostgreSQL", "RDBMS", "Datos operacionales y auditoría")
        ContainerDb(minio, "MinIO", "Object Storage", "Evidencias cifradas SSE")
        ContainerDb(redis, "Redis", "Cache", "Rate limit buckets, caché lecturas")
        ContainerQueue(rmq, "RabbitMQ", "Message Broker", "Eventos de dominio y notificaciones")

        Container(obs, "Observability Stack", "Prometheus+Grafana+Loki+Tempo", "Métricas, logs, trazas")
    }

    System_Ext(keycloak, "Keycloak", "OIDC + MFA")
    System_Ext(push, "FCM/APNs", "Push channels")

    Rel(tech, mobile, "Usa")
    Rel(jp, mobile, "Usa")
    Rel(admin, web, "Usa")

    Rel(mobile, gw, "API HTTPS")
    Rel(web, gw, "API HTTPS")

    Rel(gw, keycloak, "Token introspection/JWKS")
    Rel(gw, users, "Rutea")
    Rel(gw, dept, "Rutea")
    Rel(gw, projects, "Rutea")
    Rel(gw, work, "Rutea")
    Rel(gw, ev, "Rutea")
    Rel(gw, notify, "Rutea")
    Rel(gw, rep, "Rutea")
    Rel(gw, audit, "Rutea")
    Rel(gw, sync, "Rutea")

    Rel(users, pg, "CRUD")
    Rel(dept, pg, "CRUD")
    Rel(projects, pg, "CRUD")
    Rel(work, pg, "CRUD + OCC")
    Rel(ev, minio, "Upload/Download")
    Rel(ev, pg, "Metadata")
    Rel(rep, pg, "Read models")
    Rel(audit, pg, "Append-only")
    Rel(sync, pg, "Validación de versiones")

    Rel(work, rmq, "Publica eventos")
    Rel(sync, rmq, "Publica eventos de sincronización")
    Rel(notify, rmq, "Consume eventos")
    Rel(notify, push, "Envía push mínimo")

    Rel(users, obs, "Logs/métricas/trazas")
    Rel(work, obs, "Logs/métricas/trazas")
    Rel(audit, obs, "Logs/métricas/trazas")
```

