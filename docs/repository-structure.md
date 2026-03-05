# Estructura de repositorios

Monorepo recomendado:

```text
cidfae-mission-platform/
  apps/
    mobile/                  # Flutter app (offline-first)
    web-admin/               # Next.js admin portal
  services/
    api-gateway/             # Kong/Envoy config + WAF policies
    users-service/           # NestJS domain service
    departments-service/
    projects-service/
    workorders-tasks-service/
    evidence-service/
    notifications-service/
    reports-service/
    audit-service/
    sync-service/
  packages/
    authz-policy/            # RBAC + ABAC policy engine shared
    event-contracts/         # DTO/events schemas (JSON Schema/Avro)
    observability/           # OTel instrumentation shared
    security/                # crypto helpers, hashing chain utils
    ui-kit/                  # design system reusable components
  infra/
    terraform/               # VPC, subnets, IAM infra
    kubernetes/
      base/
      overlays/dev/
      overlays/staging/
      overlays/prod/
    keycloak/
      realms/
      clients/
    postgres/
      migrations/
    minio/
      policies/
    rabbitmq/
      topology/
    grafana/
      dashboards/
    ci-cd/
      pipelines/
      supply-chain/          # sbom, signing, provenance
  docs/
    architecture/
    runbooks/
    hardening/
```

## Estrategia de ramas

- `main`: producción
- `develop`: integración
- `release/*`: preparación a producción
- `hotfix/*`: parches críticos

## Estándares transversales

- Contratos API versionados (`/api/v1`)
- Migraciones SQL inmutables
- OpenTelemetry obligatorio
- Correlación `request-id` end-to-end
- Pruebas mínimas por PR: unit + integration + security scan

