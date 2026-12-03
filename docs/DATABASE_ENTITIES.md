# Database Entities

Use UUID primary keys, UTC timestamps, soft deletion where user-visible
history matters, and unique constraints within the owning tenant/account.

| Entity | Key relationships and constraints |
| --- | --- |
| User | One identity; unique normalized mobile/email; session and device children. |
| RoleAssignment | User to role and tenant/company; unique active assignment. |
| Profile | One per role assignment; profile fields are not authorization. |
| Address | Belongs to profile; one optional primary address per profile. |
| Document | Belongs to profile; object key, checksum, type, verification status. |
| ServiceCategory / Service | Catalog hierarchy; localized names and active flags. |
| ProviderService | Provider to service with experience, price/range and active state. |
| ProviderLocation | Provider coverage/branch location with geospatial index. |
| PortfolioItem | Provider-owned work item and media references. |
| SavedProvider | Unique `(customer_id, provider_id)`. |
| ServiceRequest | Customer, provider/assignment, address, schedule, status and idempotency key. |
| Requirement | Customer-posted open need with matching/response children. |
| Job | Request/requirement assignment, technician, schedule and status history. |
| Company | Provider organization and tenant boundary. |
| CompanyMember | User-company membership, role, invitation and status. |
| Branch | Company/corporate branch, address, contacts and active state. |
| Equipment | Corporate asset, branch, service coverage and maintenance metadata. |
| Contract | Corporate/provider AMC, covered services, dates, renewal state. |
| AMCEnquiry | Corporate/provider enquiry with draft/submitted/status history. |
| Quotation | Company/provider quote linked to request or AMC enquiry; versioned. |
| Invoice | Quote/contract/job billing record; immutable totals and payment state. |
| Ticket | Corporate issue linked to equipment/provider/branch with status history. |
| ServiceEvent | Unified history event for request, job, ticket and contract activity. |
| Conversation | Participant set and optional request/job/ticket link. |
| Message | Conversation member, sender, body/media, delivery/read timestamps. |
| Notification | Recipient, type, payload, read time and delivery status. |
| Verification | Provider/KYC review decision, reviewer and evidence. |
| AuditLog | Actor, tenant, action, entity, before/after summary, IP/device metadata. |

Foreign keys must be tenant-scoped. Status transitions should be represented by
append-only history rows, not only a mutable current status. Payment records
must be reconciled from provider webhooks.
