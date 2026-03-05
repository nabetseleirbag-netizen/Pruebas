# C4 - Nivel 3 (Componentes: WorkOrders/Tasks Service)

```mermaid
flowchart LR
    A[API Controller] --> B[AuthZ Guard RBAC+ABAC]
    B --> C[Command Handlers]
    C --> D[Task Aggregate]
    D --> E[(PostgreSQL)]
    C --> F[Outbox Table]
    F --> G[Outbox Publisher]
    G --> H[(RabbitMQ)]
    C --> I[Audit Client]
    I --> J[Audit Service]

    K[Query Controller] --> L[Read Model Repository]
    L --> E

    M[Sync Controller] --> N[Conflict Resolver]
    N --> D
    N --> O[Version Check (OCC)]
```

## Notas

- Control de concurrencia optimista (campo `version`) en `work_orders`, `tasks`, `task_checklist_items`.
- Cada comando de escritura genera evento de auditoría y evento de dominio (outbox pattern).
- Resolución de conflictos offline: `server-wins` + re-aplicación asistida.

