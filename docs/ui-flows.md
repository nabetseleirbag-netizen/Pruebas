# Flujos UI principales

## 1. Login seguro (móvil/web)
1. Usuario ingresa credenciales.
2. Redirección OIDC a Keycloak.
3. MFA obligatorio para ADMIN/JP.
4. Se emite JWT corto + refresh token rotado.
5. App almacena tokens en storage seguro (Keychain/Keystore).

## 2. Crear orden semanal (Jefe de Proyecto)
1. Selecciona proyecto y semana.
2. Define objetivo operativo, clasificación y unidad.
3. Crea WorkOrder + tareas iniciales.
4. Sistema valida políticas ABAC.
5. Se registran eventos en auditoría y se notifican asignados.

## 3. Ejecución offline (Técnico)
1. Técnico abre tareas en campo sin conectividad.
2. Marca estado, checklist y adjunta evidencia.
3. Cada acción se guarda en DB local cifrada y en cola de eventos.
4. UI muestra "pendiente de sincronizar".
5. Al recuperar red, se envía lote con control de versiones.

## 4. Resolución de conflicto
1. Servidor detecta `version` desactualizada.
2. Devuelve conflicto 409 con estado servidor.
3. Usuario escoge: aceptar servidor / re-aplicar / comentario de corrección.
4. Se crea AuditEvent de resolución.

## 5. Dashboard semanal (Director)
1. Selecciona semana y filtros (depto/proyecto/unidad).
2. Ve avance (%), backlog/completadas, riesgos y heatmap.
3. Exporta informe PDF/Excel firmado lógicamente.

## Wireflow de pantallas

```mermaid
flowchart TD
    A[Login OIDC] --> B[Home]
    B --> C[Inbox Tareas]
    B --> D[Work Orders Semanales]
    B --> E[Dashboards]
    C --> C1[Detalle Tarea]
    C1 --> C2[Checklist]
    C1 --> C3[Evidencias]
    C1 --> C4[Comentarios]
    C1 --> C5[Time Logs]
    D --> D1[Detalle WO]
    D1 --> D2[Crear/Asignar tareas]
    E --> E1[KPIs Semanales]
    E --> E2[Exportar PDF/Excel]
    B --> F[Auditoría]
    F --> F1[Consulta eventos]
    F --> F2[Verificar hash chain]
```

