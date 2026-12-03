# Company Backend API Requirements

The frontend requires server-authoritative replacements for the following local repositories and actions.

## Identity And Tenant Policy

- Company, user, employee membership, branch and role resources with stable IDs.
- Tenant and branch authorization on every read and mutation.
- Employee invitation, account linking, suspension, revocation and audit history.
- Permission evaluation returned with permitted next actions and conflict versions.

## Marketplace And CRM

- Company service catalogue, coverage polygons/radii, capacity and availability.
- Requirement-scoped lead offers with consent channels, paid-first sequential dispatch, timeout, decline and fallback.
- Customer relationship records derived only from permitted requirement/job events.
- Job-scoped messaging and contact grants; no unrestricted customer contact export.

## Workforce And FSM

- Employee schedules, leave, attendance, workload and branch assignment.
- Work order assignment, reassignment, status history, reports, approvals and idempotency.
- AMC contracts, assets, preventive-maintenance schedules and renewal reminders.

## Commercials And Trust

- Versioned quotes, booking/schedule changes, GST invoices, payment intents, receipts, refunds and reconciliation.
- Subscription plans, entitlement windows, payment state and lead eligibility without ranking override.
- Secure documents/media, KYC review, moderation and verified completed-job reviews.
- Notifications, delivery/read state, support cases and immutable audit events.

All APIs must return server versions, permitted actions, conflict codes and authoritative state. Local demo IDs and amounts must not be treated as production identifiers or prices.
