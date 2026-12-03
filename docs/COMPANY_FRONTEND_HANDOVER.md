# Company Frontend Handover

Phase 3 Company work is locally connected but remains a demo frontend.

Phase 5 adds `CompanyMarketplaceRepository`, which reads canonical marketplace leads/jobs and materializes one accepted requirement into the company-scoped workforce queue. It does not create a duplicate quote, booking, payment or review workflow.

## Main Files

- `lib/features/company/presentation/company_dashboard.dart`
- `lib/features/company/presentation/company_workspace_screen.dart`
- `lib/features/company/presentation/company_portfolio_screen.dart`
- `lib/features/company/presentation/company_support_screen.dart`
- `lib/features/company/presentation/company_settings_screen.dart`
- `lib/features/company/data/company_workspace_repository.dart`
- `lib/features/company/data/company_local_repository.dart`
- `lib/features/company/domain/company_workspace_models.dart`
- `lib/features/company/domain/company_local_models.dart`
- `lib/features/workforce/data/workforce_repository.dart`
- `lib/features/workforce/presentation/workforce_screens.dart`

## Local Contracts

- Company workspace storage key: `sabsudhrega_company_workspace_v1:<companyId>`.
- Workforce storage key: `sabsudhrega_workforce_v1:<companyId>`.
- Invalid or mismatched local records are discarded and replaced with deterministic demo seed data.
- Portfolio, support ticket and notification preference keys are separately scoped by Company ID using `sabsudhrega_company_*_v1:<companyId>` keys.
- Customer marketplace records remain in the canonical Customer `MarketplaceStore`; Company workspace records do not bypass consent or dispatch rules.

## Verification

- `dart format` completed on changed Dart files.
- `flutter analyze` passes.
- Focused Company, workforce and compact-layout tests pass.
- `company_local_repository_test.dart` covers portfolio lifecycle/status transitions, ticket attachments/status, settings persistence and Company isolation. Compact Hindi coverage includes the portfolio, support and settings screens.
- The prior Company baseline was 279 tests. Phase 5 cross-role coverage adds Company buyer/provider lifecycles, workforce materialization and immutable review assertions. The final full suite passes **294 tests**. No physical-device verification was performed.

## Honest Limitations

No production authentication, authorization, backend synchronization, payment gateway, GST filing, KYC moderation, durable uploads, push delivery, external support delivery, server review/publication moderation, live routing or physical-device verification is included. Portfolio media and support attachments retain metadata only; local Published is not a server publication decision.
