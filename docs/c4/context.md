# C4 - Nivel 1 (Contexto)

```mermaid
C4Context
    title CIDFAE Mission Tasks - System Context

    Person(tech, "Técnico", "Ejecuta tareas en campo, adjunta evidencias")
    Person(jp, "Jefe de Proyecto", "Planifica y supervisa")
    Person(dir, "Director", "Monitorea KPIs y riesgos")
    Person(auditor, "Auditor", "Revisa bitácoras y cumplimiento")

    System(system, "CIDFAE Mission Tasks", "Gestión de órdenes de trabajo, tareas y evidencias")

    System_Ext(keycloak, "Keycloak", "OIDC/OAuth2, MFA, federation")
    System_Ext(push, "APNs/FCM", "Notificaciones push")
    System_Ext(siem, "SIEM institucional", "Correlación y monitoreo de seguridad")

    Rel(tech, system, "Gestiona tareas y evidencias", "HTTPS/TLS")
    Rel(jp, system, "Gestiona proyectos/ordenes", "HTTPS/TLS")
    Rel(dir, system, "Consulta dashboards/reportes", "HTTPS/TLS")
    Rel(auditor, system, "Consulta auditoría", "HTTPS/TLS")

    Rel(system, keycloak, "Autenticación/autorización", "OIDC/JWT")
    Rel(system, push, "Envía eventos de notificación", "Push APIs")
    Rel(system, siem, "Exporta logs, eventos y alertas", "Syslog/HTTPS")
```

