# CIDFAE Mission Tasks Platform

Arquitectura de referencia para una plataforma tipo **Microsoft To Do** con:

- App móvil iOS/Android (offline-first)
- Web admin (centro de mando)
- Seguridad Zero Trust con RBAC + ABAC
- Auditoría inmutable con hashing encadenado
- PostgreSQL + MinIO + Keycloak + API Gateway/WAF

## Entregables incluidos

1. Diagramas C4 (`docs/c4/`)
2. Esquema SQL (`db/schema.sql`)
3. Endpoints REST (`api/endpoints.md`)
4. Estructura de repositorios (`docs/repository-structure.md`)
5. Flujos UI (`docs/ui-flows.md`)
6. Checklist de hardening (`docs/hardening-checklist.md`)

## Stack recomendado

- **Mobile:** Flutter
- **Web admin:** Next.js
- **Backend:** NestJS (servicios por dominio)
- **IAM:** Keycloak (OIDC/OAuth2)
- **DB:** PostgreSQL
- **Storage:** MinIO (S3 compatible)
- **Queue/Event bus:** RabbitMQ
- **Observabilidad:** Prometheus + Grafana + Loki + OpenTelemetry
- **Orquestación:** Kubernetes

## Principios de diseño

- Zero Trust
- Least Privilege
- Defensa en profundidad
- Auditoría no repudiable
- Resiliencia offline-first
- Observabilidad total

