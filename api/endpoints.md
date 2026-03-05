# API REST (v1)

Base URL: `/api/v1`
Auth: `Authorization: Bearer <JWT>`
Headers transversales: `X-Request-Id`, `X-Device-Id`, `If-Match` (OCC), `X-Classification-Context`

## IAM / Sesión
- `GET /auth/me` - perfil y claims efectivos
- `GET /auth/permissions` - permisos RBAC+ABAC efectivos

## Usuarios
- `GET /users`
- `POST /users`
- `GET /users/{id}`
- `PATCH /users/{id}`
- `POST /users/{id}/deactivate`

## Departamentos
- `GET /departments`
- `POST /departments`
- `GET /departments/{id}`
- `PATCH /departments/{id}`

## Proyectos
- `GET /projects`
- `POST /projects`
- `GET /projects/{id}`
- `PATCH /projects/{id}`
- `POST /projects/{id}/members`
- `DELETE /projects/{id}/members/{userId}`

## Work Orders
- `GET /work-orders?week=2026-W10`
- `POST /work-orders`
- `GET /work-orders/{id}`
- `PATCH /work-orders/{id}`
- `POST /work-orders/{id}/close`

## Tasks
- `GET /tasks?projectId=&assigneeId=&status=&dueFrom=&dueTo=`
- `POST /tasks`
- `GET /tasks/{id}`
- `PATCH /tasks/{id}`
- `POST /tasks/{id}/status`
- `POST /tasks/{id}/assign`
- `POST /tasks/{id}/checklist`
- `PATCH /tasks/{id}/checklist/{itemId}`
- `POST /tasks/{id}/comments`
- `POST /tasks/{id}/timelogs`

## Evidencias
- `POST /evidences/presign-upload`
- `POST /evidences/complete-upload`
- `GET /tasks/{id}/evidences`
- `POST /evidences/{id}/presign-download`

## Sincronización offline
- `POST /sync/batch` - recibe lote de eventos offline
- `GET /sync/pull?since=2026-03-01T00:00:00Z` - delta de cambios
- `POST /sync/conflicts/{conflictId}/resolve`

## Notificaciones
- `GET /notifications`
- `POST /notifications/devices/register`
- `POST /notifications/{id}/ack`

## Reportes
- `GET /reports/weekly-summary?week=2026-W10`
- `GET /reports/dashboard`
- `POST /reports/export/pdf`
- `POST /reports/export/excel`

## Auditoría
- `GET /audit/events?from=&to=&actor=&action=&entityType=`
- `GET /audit/events/{eventUuid}`
- `GET /audit/verify-chain?fromId=&toId=`

## Convenciones de concurrencia y conflictos
- Escrituras requieren `If-Match: W/"<version>"`.
- En conflicto devuelve `409 Conflict` con:
  - `serverVersion`
  - `serverState`
  - `clientPayload`
  - `resolutionOptions: [accept_server, reapply_changes, create_correction_comment]`

