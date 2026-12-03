# Corporate Backend API Requirements

## Organization And Access

- Organization, user, employee membership, branch, facility and department resources.
- Organization-scoped authorization for every record and branch filter.
- Roles for organization administrator, branch manager, facility manager, finance manager and requester.
- Invitation, account-link, deactivation, permission and audit resources.

## Assets And Maintenance

- Asset register with serial/model/manufacturer, installation, warranty, location, department, documents and history.
- Recurring schedules, recurrence rules, checklists, reminders, overdue jobs and completion evidence.
- AMC enquiries, versioned quotations, contracts, covered assets/branches, visits and renewal state.

## Marketplace Lifecycle

- Corporate requirement ownership, branch/asset context, direct/open provider type and communication consent.
- Eligibility using service coverage, location, provider verification, entitlement and capacity.
- Paid-first sequential offers, deadlines, decline/timeout fallback, atomic unique assignment and contact grants.
- Separate quote, quote approval, booking, schedule, work report, completion, invoice, payment and verified review resources.

## Commercials And Compliance

- Approval policies and thresholds managed by organization administrators, never hardcoded in clients.
- GST invoices, purchase orders, cost allocation, payment intents, signed gateway webhooks, receipts and reconciliation.
- Secure document/media storage, QR/barcode lookup, moderation, notification outbox, support cases and immutable audit events.

All commands require authenticated actor, organization membership, expected resource version and idempotency key. APIs must return permitted actions and conflict states without exposing private provider/customer contact.
