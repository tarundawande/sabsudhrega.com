# Consolidated Backend API Requirements

The backend must replace local adapters without changing the user-facing state contract.

## Required resources

- Authenticated users, roles, organizations, branches, professionals, companies, employees and stable provider IDs.
- Service catalogue, coverage areas, radii, schedules, capacity, verification and subscription entitlements.
- Requirements, consent grants, dispatch runs, candidates, offers, assignments and audit events.
- Versioned quotes, bookings, slots, work orders, reports, completion acknowledgements and invoices.
- Payment intents, signed gateway webhooks, settlement, receipts, refunds and reconciliation.
- Job-scoped messages, notification outbox/delivery/read state, media/document access and moderation.
- Completed-job reviews, publication decisions, aggregates, replies, abuse reports and immutability.

## Command requirements

Every mutation returns authoritative resource version and permitted next actions. Commands require authenticated actor, tenant/branch scope, idempotency key and optimistic concurrency version. The server enforces paid-first eligible sequential dispatch, one live offer, timeout/fallback, direct binding, contact grants, revocation, assignment uniqueness and review ownership.

## Corporate requirements

Approval chains, requester/manager/finance permissions, branch scope, assets, contracts, AMC, purchase orders and retention must be server-owned. Legacy workflow records must migrate into organization-owned resources or remain explicitly read-only; they must not create a second marketplace lifecycle.
