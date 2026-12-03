# Remaining Backend Dependencies

Date: 2 December 2026

This document separates frontend readiness from production capability. The Flutter frontend has local screens, validation, repository seams and demo states for the listed workflows. It does not implement production backend behavior.

## Identity And Tenant Security

- OTP identity verification, social login, recovery, revocation, device security and session expiry.
- Role-based authorization for Customer, Individual Technician, Service Provider Company and Corporate Customer.
- Organization membership, branch scope, workforce role permissions and row-level access.
- Server-owned account deletion, privacy export, retention and audit policy.

## Marketplace Authority

- Provider identity and eligibility mapping for registered Technician and Company accounts.
- Geocoded location, service radius, branch coverage, capacity, schedules and availability.
- Paid entitlement and free fallback policy enforcement.
- Atomic requirement submission, idempotency, dispatch runs, one live offer, deadlines, retries, stale-event rejection and unique assignment.
- Contact grants, consent records, channel delivery, cancellation revocation and audit without contact leakage.

## Lifecycle And Workforce

- Versioned quotations, expiry and authoritative revision acceptance.
- Booking confirmation, slot agreement, check-in, work reports and completion acknowledgement.
- Company workforce membership, assignment, reassignment, attendance, branch authorization and real-time job state.
- Corporate approval thresholds, purchase orders, provider acceptance, work-order linkage and synchronization.

## Money And Documents

- Payment intents, signed gateway webhooks, failure/retry/settlement, refunds and reconciliation.
- GST/legal invoice authority, credit notes, receipts and payout ledger.
- Secure KYC/document/media upload, scanning, metadata stripping, moderation, access expiry and durable download.
- Server-controlled document versions and audit trail.

## Communication And Trust

- Transactional notification outbox, push/email/SMS delivery, read state and retry policy. The frontend now provides local category/read/preferences/pending/failed/retry state through `LocalNotificationRepository`.
- Job-scoped chat transport, message moderation, retention and organization outbox. The frontend now provides local Corporate conversation history and retryable local message state.
- Review publication/moderation, replies, abuse reports, rating aggregation and verified identity.
- External support/complaint ticketing and SLA state.

Company support tickets, attachments metadata, local conversation messages and status history now exist as frontend local-demo seams. They do not open external tickets or deliver messages.

## Analytics And Operations

- Server analytics, exports, operational dashboards and tenant-safe reporting.
- Calendar/routing/maps/GPS integrations and conflict detection.
- Production catalogue, translation/content management and provider profile approval.

## Frontend Integration Contract Required

The backend should expose stable IDs, resource versions, permitted next actions, conflict codes, authoritative state, idempotency keys, pagination and explicit redacted/authorized projections. Existing local repositories are seams only; local SharedPreferences must not be treated as authentication, authorization or synchronization.

## Owner Decisions Before Backend Handover

- Approve identity, payment, storage/media, notification/messaging and maps providers.
- Approve provider KYC, moderation, review and support policy.
- Approve commercial subscription, commission and payout rules.
- Approve tenant/RBAC model, API contract, retention policy and production bundle/signing ownership.
