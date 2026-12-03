# Cross-Role Test Coverage

## Automated coverage

`test/cross_role_integration_test.dart` covers 13 scenarios:

- Customer -> Individual Technician offer, acceptance and quote.
- Customer -> Service Provider Company offer, acceptance, quote and workforce job.
- Corporate -> Individual Technician direct acceptance.
- Corporate -> Service Provider Company direct acceptance and workforce job.
- Full quote, booking, scheduling, work, payment, receipt and immutable review lifecycle for all four combinations.
- Direct requests do not spill to another provider.
- Paid-first dispatch advances to eligible free fallback.
- Missing consent/channel input is rejected.
- Unauthorized provider commands are rejected.
- Duplicate reviews are rejected.
- Buyer partitions remain separate across account switching.

## Existing supporting coverage

- `test/marketplace_rules_test.dart`: state machine, quote, payment and review rules.
- `test/verified_service_review_test.dart`: review authorization, correction and read-only behavior.
- `test/technician_marketplace_integration_test.dart`: Customer-Technician connected journey.
- `test/company_workspace_repository_test.dart`: Company isolation and workspace persistence.
- `test/corporate_enterprise_repository_test.dart`: Corporate isolation, permissions, approvals and reviews.
- Existing widget suites cover Customer tracking/contact and compact role layouts.

## Latest result

The focused cross-role file passes 13 tests. The full Flutter suite and analyzer must be rerun after any subsequent source change.
