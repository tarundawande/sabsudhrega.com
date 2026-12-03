# Individual Technician Frontend Handover

## Current status

Phase 2B Technician implementation is locally connected and automated-test ready, but remains a demo frontend. It is not production-ready, backend-authorized or physically verified. Company and Corporate dashboards were not redesigned.

Phase 5 verifies both Customer and Corporate buyer partitions against this same Technician adapter. Full quote-to-review coverage and unauthorized-provider rejection pass in `test/cross_role_integration_test.dart`.

## Implemented in this phase

- Added `TechnicianIdentity` with account ID, provider ID, employee ID, name, membership and service radius.
- Added `TechnicianLead` and `MarketplaceTechnicianJob` views over the existing Customer `MarketplaceStore` requirement state.
- Added provider-side local repository commands for lead inbox, lead history, accept/decline, shared quote creation, work start, progress/report and contact-grant checks.
- Added `MarketplaceStore.providerRequirements` and `providerPerform` seams; server authorization remains mandatory in production.
- Replaced Technician dashboard Work/Jobs tabs with canonical marketplace lead/job screens.
- Added compact bilingual lead inbox, history, accepted-job cards, protected-contact messaging and status actions.
- Passed account-derived employee identity into workforce work-order navigation and removed the Rahul default fallback from the shared workforce screen.
- Account-scoped legacy Technician repository keys.
- Persisted technician online/offline state and availability hours by account.
- Removed raw Aadhaar/PAN from serialized technician registration drafts and masked those values in review.
- Added job-derived financial summary, masked bank summary, local subscription/membership management and Customer-published verified review display.
- Added Technician marketplace integration and sensitive-draft regression tests.
- Added local registration/provider record persistence with idempotent submission and pending KYC state.
- Added typed Technician KYC pending/rejected/resubmission/verified state and routed the Technician profile to it.
- Added local membership dates/expiry/suspension display and synchronized dashboard membership with the selected demo plan.
- Added editable quote line items and expiry, job-specific message inbox/thread, expense CRUD, notification preferences/read state and support case drafts.
- Added portfolio media labels/before-after metadata, active service state, primary/radius/serviceability location actions, timezone/capacity/leave availability state and active service public projection.

## Local lifecycle

Customer requirements remain stored under `marketplace_demo_v1:<buyerId>`. The Technician repository scans those buyer partitions, expires overdue offers through the existing Customer store, exposes only the current provider offer, and uses the shared state machine for accepted jobs and provider actions. The local provider identity mapping is `demo_technician` → `technician-2` → `employee-rahul` for demo compatibility only.

Provider acceptance is not booking confirmation. Provider quote issue, customer quote acceptance, customer booking confirmation, slot agreement, provider work start/report and customer completion acknowledgement remain distinct actions. Contact channels are displayed only after the shared requirement is matched and the selected grant contains those channels.

## Verification

- `flutter analyze`: clean after implementation changes.
- Focused Technician/compact/workforce/integration tests: passed after the Phase 2B additions.
- Full Flutter suite: **294 passed** after Phase 5 cross-role coverage.
- Debug APK: built successfully at `build/app/outputs/flutter-apk/app-debug.apk`.
- No screenshots, APK installation or physical-device testing were performed for this phase.

## Known demo boundaries

- `SharedPreferences` and local memory are not authorization or tenant isolation.
- Provider requirement scanning is a local adapter; production needs authenticated provider offer endpoints.
- Demo provider mapping and membership values are fixtures.
- Subscription pricing/benefits are configurable demo values, not approved commercial policy.
- Financial values derive from local job quote/receipt fields where available; bank, payout and settlement are demos.
- Portfolio media references are local labels, not uploaded media; KYC labels are not document bytes. Document moderation, push/email delivery, job chat transport/read receipts, real payments and server synchronization remain backend dependent.
- Existing legacy screens/classes remain available for compatibility and tests; the Technician dashboard now routes through canonical lead/job surfaces.
