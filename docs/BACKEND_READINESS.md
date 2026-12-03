# Backend Readiness

## Recommended Architecture

Use a modular REST API with WebSocket events for chat and operational status,
PostgreSQL for transactional data, object storage for documents/media, Redis
for OTP throttling and short-lived presence, and a managed push provider such
as FCM. Keep authentication, authorization, domain modules, and notifications
separate so the Flutter repositories can migrate one boundary at a time.

Recommended modules:

- Identity and sessions
- Profiles, documents and KYC
- Catalog and provider discovery
- Requests, bookings and jobs
- Company operations and quotations
- Corporate contracts, equipment, branches and tickets
- Billing, invoices and payments
- Chat and notifications
- Support, moderation and audit logs

REST is preferred for queryable workflows and idempotent mutations. WebSockets
are limited to chat, typing/read events, notifications and live job status.
Object storage avoids putting binary documents in PostgreSQL. A modular
monolith is the best first deployment trade-off: one deployable system with
strict module boundaries, simpler transactions, and a later path to services.

## Migration Principles

- Keep current repository interfaces and replace demo implementations behind
  them.
- Replace SharedPreferences IDs with authenticated-user scoped API calls.
- Preserve typed domain models and add DTO mappers at the data boundary.
- Return explicit loading, empty, validation, authorization and retry states.
- Never map a network timeout to a successful submission.
- Keep demo mode behind an injected repository/configuration switch.

## Operational Requirements

- TLS everywhere, short-lived access tokens, refresh-token rotation and device
  session revocation.
- Server-side role/tenant checks on every mutation.
- Rate limits for OTP, login, contact actions, uploads and ticket creation.
- Malware scanning, MIME/size limits and signed URLs for files.
- Immutable audit events for profile, KYC, assignment, contract, billing and
  permission changes.
- Observability: structured logs, traces, metrics, crash reporting and alerting.
- Admin approval queues for providers, KYC, disputes, reports and account
  suspension.
