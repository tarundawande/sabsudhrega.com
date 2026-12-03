# Cross-Role Integration Audit

Date: 2 December 2026

## Scope

This audit covers the local-demo connection between Customer, Individual Technician, Service Provider Company and Corporate Customer. The canonical marketplace implementation is `MarketplaceStore` in `lib/features/customer/data/marketplace_store.dart`.

## Verified connections

| Boundary | Local-demo result | Evidence |
|---|---|---|
| Customer -> Individual Technician | Pass | `test/cross_role_integration_test.dart` |
| Customer -> Service Provider Company | Pass | `test/cross_role_integration_test.dart` |
| Corporate Customer -> Individual Technician | Pass | `test/cross_role_integration_test.dart` |
| Corporate Customer -> Service Provider Company | Pass | `test/cross_role_integration_test.dart` |
| Company accepted work -> workforce queue | Pass | Company adapter and workforce assertion |
| Public review projection | Pass | `MarketplaceStore.publishedFor` assertion |
| Buyer partition persistence | Pass | Cross-role account-switching test |

## Rule audit

- Direct provider IDs remain stable and cannot spill into another provider.
- Open requirements use one live offer and advance through the eligible queue.
- Paid providers precede eligible free fallback providers.
- Coverage, trade, specialty, status, capacity and provider type are checked locally.
- Contact channels require explicit consent and are exposed after acceptance.
- Company acceptance creates one idempotent company-scoped workforce job.
- Quote, booking, slot, work, completion, payment, receipt and review are separate events.
- Quote versions and expiry are persisted; stale snapshots are rejected.
- Reviews require completed work, are provider/job bound and reject duplicates.
- Corporate enterprise records use organization-scoped storage; marketplace records use the organization buyer partition.

## Remaining boundary

The local adapter scans SharedPreferences partitions because no production service exists. Server authorization, tenant enforcement, concurrent dispatch, notification delivery, chat transport, payment settlement, document authority and moderation remain backend work.
