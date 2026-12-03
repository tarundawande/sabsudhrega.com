# Project Frontend Feature Coverage Matrix

| Area | Local frontend state | Cross-role evidence | Backend dependency |
|---|---|---|---|
| Customer discovery and profiles | Implemented | Existing Customer suites | Search, identity, moderation |
| Customer marketplace | Implemented | Four buyer/provider lifecycles | Dispatch, authorization, concurrency |
| Individual Technician leads/jobs | Implemented | Cross-role and Technician suites | Provider offer endpoint and workforce authorization |
| Service Provider Company workspace | Implemented | Company workspace and cross-role suites | Tenant, branch, workforce and finance APIs |
| Corporate enterprise workspace | Implemented | Corporate repository and cross-role suites | Organization, approval and retention policy |
| Quotes/bookings/work | Implemented local state machine | Full lifecycle tests | Authoritative order/work service |
| Payments/receipts | Simulated | Full lifecycle tests | Gateway, webhook and reconciliation |
| Chat/notifications | Local job-scoped projections | Existing marketplace tests | Durable delivery, moderation and outbox |
| Reviews/public profile | Verified local projection | Immutable review tests | Moderation and aggregate service |
| Media/KYC/documents | Local labels/references | Registration/KYC suites | Secure upload, scanning and retention |

No row implies production readiness. Physical QA and owner visual acceptance remain separate.
