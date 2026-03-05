# Checklist de hardening (Zero Trust / military-grade)

## Identidad y acceso
- [ ] OIDC con Keycloak y validación JWT por JWKS.
- [ ] MFA obligatorio para ADMIN, DIRECTOR y JEFE_PROYECTO.
- [ ] Sesiones cortas + rotación de refresh tokens.
- [ ] RBAC + ABAC evaluado en cada request.
- [ ] Bloqueo por intentos fallidos y detección de anomalías.

## Perímetro
- [ ] API Gateway con WAF (OWASP CRS) habilitado.
- [ ] Rate limiting por IP, usuario y dispositivo.
- [ ] mTLS interno entre gateway y servicios críticos.
- [ ] HSTS, TLS1.2+ (preferible TLS1.3) y cipher suites seguras.

## Aplicación
- [ ] Validación estricta de entrada (schema-based).
- [ ] Sanitización de salidas y CSP fuerte en web.
- [ ] Protección CSRF en panel web.
- [ ] Cabeceras seguras (`X-Frame-Options`, `X-Content-Type-Options`, etc.).
- [ ] Política segura para cargas de archivos (MIME, tamaño, antivirus).

## Datos
- [ ] Cifrado en reposo (disco, DB, backups, MinIO SSE).
- [ ] Secretos en Vault/KMS (nunca en código).
- [ ] Control de concurrencia optimista con `version` + `If-Match`.
- [ ] Auditoría append-only con hash encadenado verificado periódicamente.
- [ ] Clasificación de datos y etiquetas por sensibilidad.

## Offline-first y sincronización
- [ ] DB local cifrada en móvil.
- [ ] Cola de eventos firmada/HMAC por dispositivo.
- [ ] Reintentos exponenciales con jitter.
- [ ] Resolución de conflictos registrada en auditoría.
- [ ] Payload push mínimo (sin datos sensibles).

## Observabilidad y respuesta
- [ ] Logs estructurados con `request-id` y `user-id`.
- [ ] Trazas distribuidas (OpenTelemetry).
- [ ] Dashboards de salud + alertas de riesgo.
- [ ] Integración SIEM con casos de uso de seguridad.
- [ ] Runbooks de incidentes y simulacros trimestrales.

## Supply chain / DevSecOps
- [ ] SAST, DAST, SCA en CI/CD.
- [ ] SBOM generado por build.
- [ ] Firma de imágenes y verificación de procedencia.
- [ ] Escaneo de contenedores y políticas de admisión.
- [ ] Revisión de dependencias y parches críticos < 48h.

## Continuidad operativa
- [ ] Backups 3-2-1 cifrados.
- [ ] Pruebas de restauración mensuales documentadas.
- [ ] Estrategia multi-zona para producción.
- [ ] Objetivos RPO/RTO definidos y medidos.
- [ ] Prueba de DR anual + lecciones aprendidas.

