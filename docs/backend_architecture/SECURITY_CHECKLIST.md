# Security Checklist

## Access Control
- Enforce RBAC on every endpoint.
- Provider/client data isolation.
- Contract-scoped access.
- No cross-account data leakage.

## Authentication
- OTP expiry and throttling.
- Secure session tokens.
- Device management.
- Logout invalidation.

## Data Protection
- Encrypt sensitive data at rest.
- TLS in transit.
- Secure file URLs with expiry.
- KYC document access restricted.

## Input & API
- Request validation.
- SQL injection prevention via ORM/parameterized queries.
- XSS prevention.
- Rate limiting.
- Idempotency for payments.

## Audit & Compliance
- Audit logs for sensitive actions.
- Data retention policies.
- Account deletion workflow.
- Privacy compliance for India.

## Backups
- Encrypted backups.
- Restore testing.
- Disaster recovery plan.
