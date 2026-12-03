# SabSudhrega Frontend Completion Checklist

Audit baseline: 2026-11-23

Current phase: distinct operations modules and dashboard route audit. Local demo
operations, document generation, profile editing, and core customer/technician/
company/corporate workflows are implemented; production backend integrations
remain intentionally out of scope.

Final audit matrix and backend-readiness documentation are in `docs/`.

This checklist is maintained as the implementation progresses. The complete
route map is in `docs/ROUTE_INVENTORY.md`.
`COMPLETE` means the visible UI, navigation, local demo behavior, and relevant
tests are present. `PARTIAL` means the screen renders and some interactions
work, but important behavior is still missing. `PLACEHOLDER` means the screen
explicitly stops at a backend/demo dependency. `MISSING` means the requested
page or workflow has no implementation.

## Audit Scope

- Four account dashboards and all bottom-navigation tabs.
- Profile menus, legal/support, language, registration, and inner pages.
- Visible buttons, cards, menu rows, tabs, dialogs, forms, and demo actions.
- Existing repositories, local persistence, validation, and test coverage.
- English/Hindi and compact-layout coverage.

## Current Architecture

| Area | Current implementation | Status |
| --- | --- | --- |
| Theme | `AppColors`, `AppSpacing`, `AppRadius`, `AppTheme` | COMPLETE |
| Shared profile UI | `ProfileSection`, `ProfileOptionTile`, `ProfileHeader`, empty/dependency states | COMPLETE |
| Shared demo UI primitives | `demo_ui_widgets.dart`: demo banner, section header, search, status, form, and action widgets | COMPLETE |
| Localization | English/Hindi generated ARB localization | COMPLETE |
| Auth | Local demo accounts and debug OTP | PARTIAL |
| API client | India Post PIN lookup only | PARTIAL |
| Demo repositories | Customer, technician, corporate data repositories | PARTIAL |
| Local persistence | Locale, registration drafts, and SharedPreferences-backed profile edits | PARTIAL |
| Production backend | Not implemented by design | MISSING |
| Operations repository | Deterministic local contracts, work orders, reports, invoices, receipts, reminders, notifications, audit events, and document versions | COMPLETE demo / MISSING production |
| GST calculator | Registered/unregistered, intra/interstate, reverse-charge, exemption, and rounding support | COMPLETE demo / MISSING production verification |
| Document PDFs | AMC contracts, invoices, work reports, and receipts | COMPLETE demo |
| Distinct operations routes | GST, invoices, payments, receipts, AMC contracts, work reports, documents, and settings screens | COMPLETE demo |

## Customer Dashboard

| Page / route | Status | Missing or required demo behavior | Priority | Tests |
| --- | --- | --- | --- | --- |
| `IndividualCustomerDashboard` | PARTIAL | Persistent session data, complete local CRUD, notification state | P1 | OTP routing, compact layout, device QA |
| Customer Home tab | PARTIAL | Local marketplace remains demo-only; approved hero, compact categories, and local Top Professionals & Their Work carousel are verified | P1 | 211 tests; RMX3945 screenshots 294, 298, 299, 301, 303 |
| `CustomerExploreScreen` | PARTIAL | Real local search/filter/sort behavior; provider/company result consistency | P1 | Add search/filter tests |
| `ServiceCategoryDetailScreen` | PARTIAL | Favorite, subcategory actions, request flow, no `Coming soon` actions | P1 | Add category workflow tests |
| `TechnicianSearchResultsScreen` | PARTIAL | Search/filter/sort, provider/company cards, save/contact actions | P1 | Add discovery tests |
| `TechnicianProfileScreen` | PARTIAL | Editable/local provider details, contact options, request entry | P1 | Add detail navigation tests |
| `WorkDetailScreen` | PARTIAL | Provider/company links and meaningful favorite/contact actions | P2 | Add work-detail tests |
| `RequestServiceScreen` | COMPLETE | Local request persistence, photo count, address selection, schedule, submission, and confirmation | P0 | Customer workflow tests pass |
| `CustomerRequestsScreen` | PARTIAL | Local create/cancel/status transitions are complete; detail refresh and chat linkage remain | P0 | Customer workflow tests pass |
| `RequirementDetailScreen` | PARTIAL | Local status and related provider/job actions | P1 | Add detail action tests |
| `SavedProfessionalsScreen` | PARTIAL | Remove persistence is complete; add/favorite wiring and provider detail navigation remain | P1 | Customer workflow tests pass |
| `CustomerNotificationsScreen` | PARTIAL | Local demo notifications and read state are complete; persistence and role-wide notification repository remain | P1 | Compact layout coverage |
| `CustomerChatScreen` / `ChatDetailScreen` | PARTIAL | Local send/read state and conversation persistence | P1 | Add chat interaction tests |
| `PostRequirementScreen` | PARTIAL | Local requirement form and submission/status tracking are complete; dedicated requirement detail remains | P1 | Compact layout and request repository coverage |
| `IndividualCustomerProfileScreen` | PARTIAL | Existing requests/history/notification pages remain separate; persistent name/email/address/city, saved-address list, and notification preferences are complete | P0 | Profile detail tests pass |
| `LanguageSelectorScreen` | COMPLETE | Preserve existing local persistence | P2 | Existing compact/device coverage |
| `LegalSupportHubScreen` / legal pages | COMPLETE | Preserve navigation and localized headings | P2 | Add route smoke test |

## Technician Dashboard

| Page / route | Status | Missing or required demo behavior | Priority | Tests |
| --- | --- | --- | --- | --- |
| `IndividualTechnicianDashboard` | PARTIAL | Persistent availability, job mutations, notifications | P1 | Existing routing/compact coverage |
| Technician Home tab | PARTIAL | Meaningful dashboard actions and local status updates | P1 | Add dashboard action tests |
| `TechnicianRequirementsScreen` | PARTIAL | Accept/decline flow and local requirement state | P0 | Add accept/decline tests |
| `TechnicianJobsScreen` | PARTIAL | Local start/complete status transitions are complete; detail and scheduling remain | P0 | Inner workflow tests pass |
| `TechnicianServicesScreen` | PARTIAL | Add/edit local service save is complete; remove and richer validation remain | P1 | Inner workflow tests pass |
| `TechnicianLocationsScreen` | PARTIAL | Add/edit local location save is complete; remove and coverage validation remain | P1 | Inner workflow tests pass |
| `TechnicianPortfolioScreen` | PARTIAL | Add/edit local portfolio save is complete; remove and media state remain | P1 | Inner workflow tests pass |
| `TechnicianProfileScreen` | PARTIAL | Completion indicator and dedicated job/skills pages remain; persistent profile/category/areas/experience, portfolio, documents, and preferences are complete | P0 | Profile detail tests pass |
| Availability / work preferences | PLACEHOLDER | Local availability schedule and working hours | P0 | Add availability tests |
| Earnings / bank details | PLACEHOLDER | Safe masked demo values and local read-only/edit behavior | P1 | Add masking tests |
| KYC / documents | PLACEHOLDER | Demo document status and safe sample fixtures | P1 | Add KYC state tests |
| Technician chat/notifications | PARTIAL | Local conversation and notification mutations | P1 | Add interaction tests |
| Technician support/legal/language | PARTIAL | Shared support flow and preserved localization | P2 | Route smoke tests |

## Service Provider Company Dashboard

| Page / route | Status | Missing or required demo behavior | Priority | Tests |
| --- | --- | --- | --- | --- |
| `ServiceProviderCompanyDashboard` | PARTIAL | Company-specific repository data instead of technician reuse | P0 | Add company data tests |
| Company Home tab | PARTIAL | Enquiry, quotation, job assignment, and notification actions | P0 | Add action tests |
| `CompanyProfileScreen` | PARTIAL | Dedicated branches/teams/services/pricing pages remain; persistent business/website, addresses, portfolio, documents, and preferences are complete | P0 | Profile detail tests pass |
| Company details forms | PLACEHOLDER | Local save/cancel/validation and preview | P0 | Add form tests |
| `TechnicianRequirementsScreen` used for company | PARTIAL | Rename/role-specific company enquiry view and local actions | P1 | Add company enquiry tests |
| `TechnicianJobsScreen` used for company | PARTIAL | Assignment and job status behavior | P1 | Add assignment tests |
| `TechnicianServicesScreen` used for company | PARTIAL | Company service catalog CRUD | P1 | Add catalog tests |
| `TechnicianLocationsScreen` used for company | PARTIAL | Branch/coverage distinction and CRUD | P1 | Add branch/location tests |
| `TechnicianPortfolioScreen` used for company | PARTIAL | Company portfolio CRUD | P1 | Add portfolio tests |
| Branch management | PLACEHOLDER | Branch list/detail/edit flows | P0 | Add branch tests |
| Team members / employees | PLACEHOLDER | Member detail and local role assignment | P1 | Add team tests |
| AMC proposals / quotations | MISSING | Company-side proposal and quotation workflow | P0 | Add quotation tests |
| Company chat/notifications/settings | PARTIAL | Local state and complete controls | P1 | Add interaction tests |

## Corporate Dashboard

| Page / route | Status | Missing or required demo behavior | Priority | Tests |
| --- | --- | --- | --- | --- |
| `CorporateCustomerDashboard` | PARTIAL | Vendor discovery entry point and persistent workflow state | P0 | Add dashboard workflow tests |
| `CorporateContractsScreen` / detail | PARTIAL | Contract actions and status-linked navigation | P1 | Add contract tests |
| `CorporateEquipmentScreen` | PARTIAL | Asset detail/edit and branch association | P1 | Add asset tests |
| `CorporateTicketsScreen` / detail | PARTIAL | Local ticket creation and persistence are complete; update/status tracking and provider relationship remain | P0 | Inner workflow tests pass |
| `CorporateServiceHistoryScreen` | PARTIAL | Filter by branch/provider/equipment and useful empty states | P2 | Add filter tests |
| `CorporateBillingScreen` | PARTIAL | Invoice detail and local payment state without claiming payment | P1 | Add billing tests |
| `CorporateProvidersScreen` | PARTIAL | Save/compare still pending; local search, provider detail, enquiry, and contact links are complete | P0 | Provider discovery test passes |
| Find Service Providers | COMPLETE | Local search, service/location filters, provider detail, enquiry, and contact actions | P0 | Provider discovery and compact-layout tests pass |
| `CorporateBranchesScreen` | PARTIAL | Branch detail/edit and facility contacts | P1 | Add branch tests |
| `RaiseMaintenanceRequestScreen` | PARTIAL | Local submission and tracked enquiry; remove misleading demo toast | P0 | Add enquiry tests |
| `CorporateInvitationsScreen` | PARTIAL | Accept/reject local invitation state is complete; dashboard entry and invitation detail remain | P1 | Inner workflow tests pass |
| AMC enquiry workflow | COMPLETE | Persistent provider-linked draft, review, submission, confirmation, list, detail, and simulated status tracking | P0 | AMC workflow tests pass |
| One-time service workflow | COMPLETE | Persistent corporate-aware provider, branch, requirements, date/time, attachment, review, submission, history, detail, and simulated status flow | P0 | Service-request and compact-layout tests pass |
| Corporate profile | PARTIAL | Dedicated users/roles/preferences pages remain; persistent industry/contact, addresses, documents, and notification preferences are complete | P0 | Profile detail tests pass |
| Corporate chat/notifications/settings | PARTIAL | Local persistence and meaningful actions | P1 | Add interaction tests |

## Authentication and Registration

| Page / route | Status | Missing or required demo behavior | Priority | Tests |
| --- | --- | --- | --- | --- |
| `SignupView` | PARTIAL | Social actions and route completeness | P2 | Existing widget coverage |
| `MobileLoginView` / OTP | PARTIAL | Keep demo-only messaging clear; no production claims | P2 | Existing OTP tests |
| `EmailLoginView` | PARTIAL | Local demo email flow and meaningful Google demo action | P2 | Add email flow tests |
| Customer registration | PARTIAL | Local saved account/session representation | P1 | Existing registration tests |
| Technician registration | PARTIAL | Local submitted profile accessible after completion | P1 | Existing tests; add persistence |
| Company registration | PARTIAL | Local submitted profile accessible after completion | P1 | Existing tests; add persistence |
| Corporate registration | PARTIAL | Local submitted profile accessible after completion | P1 | Existing tests; add persistence |
| Account type placeholder routes | PLACEHOLDER | Replace with completed local demo registration paths | P1 | Add route tests |
| Registration draft stores | PARTIAL | Preserve local behavior; avoid sensitive fixture data | P1 | Existing draft tests |

## Demo Data and Repository Work

| Repository / model area | Status | Required work |
| --- | --- | --- |
| Demo accounts | PARTIAL | SharedPreferences-backed editable account/profile data; backend session remains out of scope |
| Catalog | PARTIAL | Replace placeholder-only behavior with stateful local catalog |
| Customer discovery | PARTIAL | Add fictional companies, filters, coverage, ratings, AMC flags |
| Customer requests | PARTIAL | Add create/update/status repository methods |
| Customer chat | PARTIAL | Add send/read methods and session state |
| Saved professionals | PARTIAL | Add save/remove methods and persistence |
| Technician repository | PARTIAL | Add mutations for requirements/jobs/services/locations/portfolio |
| Company repository | MISSING | Create typed company-specific repository/models |
| Corporate repository | PARTIAL | Add mutations for enquiries, invitations, assets, tickets |
| Notifications | MISSING | Create shared typed notification repository |
| AMC enquiries | COMPLETE | Typed enquiry/status model and SharedPreferences-backed local repository |
| Provider contacts | COMPLETE | Fictional phone, WhatsApp, and email actions with availability flags |

## Global UX Requirements

| Requirement | Current status | Action |
| --- | --- | --- |
| White/blue enterprise visual language | COMPLETE | Preserve |
| Shared spacing and cards | COMPLETE | Reuse existing primitives |
| Loading states | PARTIAL | Add to new async/local workflows |
| Error states | PARTIAL | Add actionable local error states |
| Empty states | PARTIAL | Add useful next actions |
| Search bars and filters | PARTIAL | Implement in discovery modules |
| Bottom sheets/dialogs | PARTIAL | Use for filters/contact confirmation |
| Keyboard-safe forms | PARTIAL | Verify every new form at compact sizes |
| Hindi/English | COMPLETE baseline | Add new strings in both ARBs |
| Large text support | PARTIAL | Test every new screen with 1.3x scaler |
| Small Android screens | PARTIAL | Test every new screen at 320x640 |
| Meaningful interactive actions | PARTIAL | Remove `Coming soon` and misleading demo success actions |

## Existing Test Baseline

- `flutter analyze`: passing at audit time.
- `flutter test`: 179 tests passing after the customer, technician, and corporate inner-workflow pass.
- Focused first-module tests: 61 tests passing, including shared demo widgets and compact layout coverage.
- Compact Hindi/layout coverage includes dashboard/profile constructors.
- RMX3945 physical QA for all four approved profile screens: passed before this phase.
- Post-first-module APK install: successful. A new account smoke pass could not
  run because the connected RMX3945 display remained in Android Doze/black
  screen state; no application exception was observed in the captured logs.
- Missing automated coverage: favorite-add wiring, dedicated notification and
  chat workflows, company-specific workflows, ticket status updates, branch/
  equipment CRUD, and technician requirement/profile preference workflows.

First-module verification:

- `dart format lib/core/widgets/demo_ui_widgets.dart test/demo_ui_widgets_test.dart`: passed.
- `flutter analyze`: passed with no issues.
- `flutter test test/demo_ui_widgets_test.dart test/compact_layout_test.dart`: 61 tests passed.
- Added `DemoProfileStore` and `DemoProfileEditor` for local display-name/email
  edits across all four profile screens; mobile identity remains read-only.
- `flutter test test/demo_profile_editor_test.dart test/demo_ui_widgets_test.dart`: passed.
- Added corporate provider search and local detail navigation using
  `DemoCorporateRepository`; `flutter test test/corporate_providers_test.dart` passed.
- Added a local AMC enquiry form from provider details with required-equipment
  validation and explicit local-only submission feedback.
- Completed persistent AMC enquiries with typed models, draft restore, review,
  confirmation, My Enquiries, detail tracking, and simulated status changes.
- `flutter analyze`: passed with no issues.
- `flutter test`: 173 tests passed.
- `flutter build apk --debug`: passed.
- Latest APK installed successfully on RMX3945. Physical smoke interaction was
  blocked because Android kept `NotificationShade` focused while the app
  activity was running; no app crash was established.
- Extended the shared local profile editor with role-specific fields for
  customer, technician, service-provider company, and corporate accounts;
  focused profile tests pass.
- Added persistent profile serialization for scalar fields, addresses, service
  areas, portfolio items, demo documents, and notification preferences.
- Existing profile menu actions for local profile data now open the shared
  editor instead of backend dependency screens.
- Latest detailed-profile APK installed successfully on RMX3945; physical
  interaction remains blocked by the device's persistent NotificationShade
  focus, with no application crash established.
- Added a persistent one-time corporate service-request workflow with draft
  restore, validation, review, submission confirmation, request history/detail,
  simulated status progression, and provider contact actions.
- `flutter analyze`: passed with no issues.
- `flutter test`: 175 tests passed.
- `flutter build apk --debug`: passed.
- Compact Hindi layout coverage now includes `RaiseMaintenanceRequestScreen`
  without overflow.
- Added persistent customer request submission/cancellation, provider search,
  saved-provider removal, local address/photo demo state, technician job status
  transitions, service/location/portfolio editors, corporate invitation actions,
  and corporate ticket creation.
- `flutter test`: 179 tests passed.
- Latest verification: `flutter analyze` passed, `flutter test` passed (179
  tests), `flutter build apk --debug` passed, and the APK installed on RMX3945.
- Final audit documentation added: `docs/FINAL_FRONTEND_AUDIT.md`,
  `docs/BACKEND_READINESS.md`, `docs/API_REQUIREMENTS.md`,
  `docs/DATABASE_ENTITIES.md`, `docs/ROLE_PERMISSION_MATRIX.md`, and
  `docs/FRONTEND_BACKEND_INTEGRATION.md`.
- Added deterministic operations seed/repository, GST calculation, local
  workflow transitions, PDF templates, and distinct operations/settings
  destinations for all four profile menus.
- Added `docs/ROUTE_INVENTORY.md` covering the four dashboards, visible profile
  options, corrected duplicate destinations, and intentionally backend-only
  actions.
- Latest verification: `flutter analyze` passed with no issues; focused
  navigation and operations tests passed (18 tests); route screens now use an
  immediate deterministic snapshot so widget tests do not block on platform
  persistence initialization.
- Removed remaining user-facing `Coming soon` actions from dashboard/category
  interactions; notification, request, technician requirement, and local
  location actions now open or mutate demo state.
- Final verification: `dart format` passed, `flutter analyze` passed, all 206
  Flutter tests passed, `flutter build apk --debug` passed, and the latest APK
  installed on RMX3945.
- Physical verification on 2026-11-23 is documented in
  `docs/DEVICE_VERIFICATION_2026-11-23.md`. Customer and technician login,
  dashboard/profile, invoice search/detail, and English layouts were exercised;
  technician operations navigation exposed and was fixed for a missing
  `DefaultTabController`; the post-fix APK was installed and retested on
  RMX3945.
- Follow-up physical QA verified technician AMC operations, company GST/AMC/
  documents/payments, Hindi/English layouts, corporate invoices/detail, AMC
  dates/status, notification settings, and security settings. Corporate Billing
  detail now opens a local demo dialog, and Corporate Service History now has a
  route with an explicit empty state. English/Hindi navigation, request
  creation, and Corporate history persistence across force-stop/relaunch were
  physically verified. The latest debug build also physically verified the
  Corporate Work Reports, Payment Receipts, and Documents routes, including
  search/filter, detail, and PDF preview behavior. Customer, Technician, and
  Company profile edits, preferences, saved records, and the Company job
  workflow survived force-stop/relaunch. Hindi AMC contract, work-report, GST
  invoice, and receipt PDFs now use the bundled Unicode-compatible Devanagari
  font and were previewed on RMX3945. The customer Edit Profile/Addresses route
  inversion was fixed. The project directory has no Git metadata; no repository
  was initialized or modified. Full frontend completion is still not claimed
  for production backend workflows.

## Implementation Order

1. Shared design-system primitives and demo-state conventions.
2. Four editable local-demo profile flows.
3. Corporate provider discovery and provider details.
4. AMC enquiry workflow.
5. One-time service request workflow.
6. Customer inner-page completion.
7. Technician inner-page completion.
8. Company inner-page completion.
9. Corporate remaining workflows.
10. Cross-dashboard tests and RMX3945 verification.

## Workforce QA Continuation: 2026-11-23

| Area | Status | Evidence / limitation |
| --- | --- | --- |
| Company-to-technician assignment, accept, start, report and approval | COMPLETE demo | Existing RMX3945 evidence and repository tests cover the connected local workflow |
| Technician rejection with reason and confirmation | COMPLETE demo | Physically exercised on RMX3945; dialog teardown assertion was fixed and retested |
| Company rejection status and reassignment | COMPLETE demo | Physically exercised; cancelled timeline and reassignment picker were verified |
| Workforce persistence after force-stop/relaunch | COMPLETE demo | Rejected status persisted on RMX3945; repository persistence tests pass |
| Employee pending/completed workload and performance metrics | COMPLETE demo | Approval and rejection/reassignment counter behavior tested and physically observed |
| Company workforce English | COMPLETE demo | Physical overview, tabs, job detail, rejection and reassignment pass |
| Company workforce Hindi | COMPLETE demo | Physical Hindi overview pass after translating notice, metrics and status labels |
| Technician workforce Hindi | COMPLETE demo | Physical assigned-jobs screen pass; demo fixture names intentionally remain source data |
| Explicit progress-update UI transition | COMPLETE demo | Physically exercised on a clean RMX3945 seed: Technician entered/saved progress, Company saw the same note and `inProgress` timeline, and the value survived force-stop/relaunch |
| Production workforce authorization/persistence/backend sync | MISSING by design | Requires backend APIs, server-side permissions, conflict handling and real-time synchronization |

Current verification totals: `flutter analyze` passes, `210` Flutter tests pass, and `flutter build apk --debug` passes. The complete dashboard regression evidence remains in `docs/DEVICE_VERIFICATION_2026-11-23.md`; no unrelated completed module was rebuilt or redesigned.

## Completion Rule

Do not mark a row complete until its visible controls have a meaningful local
demo action, the resulting state is visible, English/Hindi strings exist, the
screen survives compact and large-text layouts, and focused tests pass.
