# Corporate Existing System Audit

Audit date: 2026-12-02

## Existing State

Corporate previously had a dashboard, AMC contracts, equipment, tickets, branches, providers, billing, documents, invitations, one-time service requests and AMC enquiry screens. The UI was useful for route coverage but most records were static or stored under global keys such as `corporate_demo_tickets`. Service requests and AMC drafts were not organization-scoped. Dashboard metrics used a fixed expiry value and mixed tickets with completed service counts.

## Phase 4 Changes

- Added `CorporateEnterpriseRepository` and typed organization records.
- Added organization-scoped persistence and mismatch rejection.
- Added enterprise tabs for overview, requests, facilities/assets, approvals, finance and vendors/team.
- Added derived metrics, search, branch/status filters and operational status actions.
- Added canonical `MarketplaceStore` submission for Corporate requirements using consented in-app communication, with internal approval kept separate.
- Added permission-aware approval, verified review eligibility and one-review enforcement.
- Preserved existing Corporate screens and registration routes for compatibility.

## Remaining Risks

- Legacy Corporate routes still use shared demo repositories and must be migrated before production.
- Local records are not server authorization or a secure organization boundary.
- Payment, documents, QR/barcode scanning, push reminders and provider responses remain simulated or backend-dependent.
