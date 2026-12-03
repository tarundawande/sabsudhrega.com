# Customer Backend API Requirements

## Identity and authorization

- Authenticated buyer session with stable account ID, role, consent version, session expiry and device/session revocation.
- Server authorization for every requirement, contact projection, conversation, document, review, deletion request and aftercare record.
- Never use local preferences, client-supplied provider IDs or UI state as authorization.

## Core resources

`Customer`, `Address`, `ServiceCategory`, `Professional`, `CompanyBranch`, `PortfolioProject`, `Requirement`, `LeadOffer`, `ContactGrant`, `Quote`, `Booking`, `WorkReport`, `Invoice`, `PaymentIntent`, `Receipt`, `Conversation`, `Message`, `Notification`, `Review`, `Complaint`, `WarrantyClaim`, and `MaintenancePlanEnquiry` require stable IDs, created/updated timestamps, owner IDs and schema versions.

## Required contracts

- Discovery: category/service search, validated address/coordinates, coverage/radius/branches, verified rating aggregates, pagination, filters and explicitly labelled sponsored results.
- Requirements: create/update/cancel/retry with target type, service, address, media references, contact preferences and customer consent.
- Dispatch: paid eligibility, sequential offers, timeout/decline, fallback, duplicate prevention, atomic acceptance and contact grant projection.
- Quotes/bookings: versioned quote revisions, expiry, accept/decline, separate booking confirmation, slot reservation/change approval and optimistic concurrency.
- Work/payment: work reports and customer acknowledgement; invoice lines/taxes; payment intent and signed webhook settlement; failure, pending, refund and reconciliation states.
- Messaging/notifications: job-scoped participants, channel consent, delivery/read status, moderation, transactional outbox and authorized deep links.
- Reviews: completed-job eligibility, one review per job, immutable submitted version, moderation state, public aggregate projection and abuse/report workflow.
- Documents/media: signed upload/download references, file constraints, ownership, retention and expiry; no local picker path is an API identifier.
- Account/aftercare: address CRUD, saved providers, preferences, privacy export/deletion workflow, complaint state, warranty entitlement and maintenance consent.

## Client integration shape

Repositories should expose typed models and commands returning authoritative resource versions plus permitted next actions. Commands need idempotency keys and conflict/error codes. Repositories must support refresh, pagination, retry, offline-safe draft state and server reconciliation without changing Customer widgets.

## Demo boundary

The current implementation uses `DemoSessionStore`, `SharedPreferences`, demo repositories, simulated dispatch/provider replies, local invoices and local review projections. None of those are production authorization, payment, notification, moderation, upload or synchronization implementations.
