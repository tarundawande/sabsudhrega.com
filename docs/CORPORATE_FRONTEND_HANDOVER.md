# Corporate Frontend Handover

Phase 4 Corporate work adds an organization-scoped local enterprise workspace while preserving Customer, Individual Technician and Service Provider Company surfaces.

Phase 5 verifies Corporate organization IDs as canonical marketplace buyer owners for both Individual Technician and Service Provider Company paths. Direct provider binding, full lifecycle state transitions and immutable verified reviews are covered without bypassing the organization partition.

## Main Files

- `lib/features/corporate/presentation/corporate_dashboard.dart`
- `lib/features/corporate/presentation/corporate_enterprise_screen.dart`
- `lib/features/corporate/data/corporate_enterprise_repository.dart`
- `lib/features/corporate/domain/corporate_enterprise_models.dart`
- `test/corporate_enterprise_repository_test.dart`
- `lib/features/corporate/data/corporate_conversation_repository.dart`
- `lib/features/corporate/presentation/corporate_communication_screen.dart`
- `lib/features/notifications/data/local_notification_repository.dart`
- `lib/features/notifications/presentation/notification_center_screen.dart`

## Local Contracts

- Storage key: `sabsudhrega_corporate_enterprise_v1:<organizationId>`.
- Corporate organization ID is the active account ID, with `demo_corporate` as the fixture fallback.
- Corporate requirement creation delegates to the canonical `MarketplaceStore` buyer partition and uses in-app consent.
- Internal approval, provider acceptance, quotation, booking, scheduling, work, invoice, payment and review remain separate local states.
- Reviews require completed work and are rejected on duplicate submission.
- Corporate communication is organization- and job-scoped, with local conversation history and a local outbox that records pending, failed and retry states. It does not expose provider contact details or claim external delivery.
- Shared local notifications use account/organization scope and support category filters, category preferences, read/unread state, mark-all-read and retryable local event status.

## Verification

- Focused Corporate compact-layout tests pass.
- Organization isolation, permission, approval, lifecycle and review tests are included in `test/corporate_enterprise_repository_test.dart`.
- `dart format lib/features/corporate test/corporate_enterprise_repository_test.dart` completed.
- `flutter analyze` passes.
- Focused notification, Corporate conversation and Corporate compact-layout tests pass; the full Flutter suite passes **335 tests**.
- The prior Corporate baseline was 282 tests. Phase 5 cross-role coverage adds Corporate buyer/provider lifecycle, persistence and authorization assertions. The final full suite passes **294 tests**.
- `flutter build apk --debug` succeeds at `build/app/outputs/flutter-apk/app-debug.apk`.
- No screenshots, APK installation or physical-device verification was performed.

## Limitations

SharedPreferences is not production authorization. Legacy Corporate repositories remain for compatibility and need migration to the organization-scoped backend contract. Payments, documents, QR/barcode, provider contact exchange, push/external delivery, server outbox synchronization, GST filing and physical verification remain unimplemented or simulated.
