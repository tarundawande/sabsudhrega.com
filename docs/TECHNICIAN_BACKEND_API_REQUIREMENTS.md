# Individual Technician Backend API Requirements

## Identity and authorization

- Authenticated account, provider and optional company-employee IDs must be server-assigned and immutable.
- Every provider offer, requirement, job, quote, contact grant, document, review and financial record must be authorized against the authenticated provider and organization.
- A provider must never select an account/provider/employee ID from the client to gain access.
- Independent Technician and Company employee membership require separate policy and revocation state.

## Required resources

`TechnicianAccount`, `ProviderProfile`, `ServiceCapability`, `Qualification`, `CoverageArea`, `AvailabilitySchedule`, `Subscription`, `Requirement`, `LeadOffer`, `Assignment`, `ContactGrant`, `Conversation`, `Quote`, `Booking`, `WorkOrder`, `WorkReport`, `Invoice`, `Payment`, `Payout`, `Expense`, `PortfolioProject`, `MediaAsset`, `Review`, `ReviewReply`, `Notification`, `KycSubmission`, `BankAccount` and `AuditEvent` need stable IDs, owner/tenant IDs, version, timestamps and state.

## Required endpoint families

- Registration/auth: OTP verification, account creation, provider profile, session/device revocation and role authorization.
- KYC/media: secure upload initiation, scan/moderation status, verification decision, rejection reason, resubmission, signed private downloads and retention.
- Profile/catalogue: services, qualifications, coverage radius/polygons, locations, availability, working hours and portfolio media.
- Membership: plan catalogue, configurable benefits, subscription purchase/renewal/expiry/suspension and lead entitlement.
- Leads: authenticated provider offer list, direct/open target, redacted preview, deadline, accept/decline, decline reason, expiry, retry and audit.
- Contact/chat: field-level grant projection, selected Call/Message/Email consent, job-scoped thread, delivery/read status, block/revoke and moderation.
- Jobs: requirement/assignment, quote revisions, customer acceptance, booking confirmation, slot proposal/agreement, work start, progress, report, acknowledgement, cancellation and disputes.
- Finance: invoice lines/GST, payment intent/webhook, receipt, payout ledger, bank verification, expenses, refunds and reconciliation.
- Reviews: authorized completed-job projection, immutable review association, aggregates, provider reply/report and moderation.
- Notifications/support: transactional outbox, preferences, read cursors, complaints, deletion/export and audit history.

## Security and concurrency

Server time, resource versions, idempotency keys, compare-and-swap transitions and unique active-offer/assignment constraints are required. Acceptance must recheck provider eligibility, plan entitlement, coverage, availability, capacity, blocks and deadline. No client `paid`, `verified`, `distance`, `match` or `unlock` field may authorize a lead or contact read.

Customer exact address, phone, email and media remain redacted until the authorized requirement-specific grant and consent allow the field. Public profile, portfolio and review projections must never contain private KYC, bank or raw contact data.

## Client repository seam

Repositories should return typed records, resource versions and permitted actions. The current `TechnicianMarketplaceRepository` is a local adapter over Customer `MarketplaceStore`; it must be replaceable by authenticated API calls without redesigning Technician widgets. Local preferences are drafts/cache only and cannot be a production authorization source.

## Phase 2B client seams now exercised

The local frontend now also exercises replaceable seams for registration/provider records, KYC submission status, membership entitlement display, quote line-item revisions, job-scoped message events, account-scoped expenses, notification preferences/read state, support case drafts, portfolio media metadata, active services, coverage radius/primary location and availability capacity/leave. These records are intentionally local demo state. They do not replace the authenticated server resources above or authorize a lead, contact grant, verification decision, payment, payout, public publication or support SLA.
