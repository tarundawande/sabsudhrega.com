# Customer Phase 1A — implementation and visual review

## Final refinement update — 1 December 2026

Search surface/relevance and keyboard/navigation issues from the physical review have been corrected. The approved normal hero's EN/HI fallback crops remain pixel-identical. Final validation: **230 Flutter tests PASS, analysis clean, debug APK built and installed in place on RMX3945**; 25 updated physical screenshots and 14 separate widget renders. See [final refinement evidence](customer_phase_1a/final_refinement/FINAL_UX_REFINEMENT.md) for the APK hash, actual device results, visual recommendations and continuous log. Serialized video ownership fixes confirmed initialization/navigation races; the **native MediaCodec dead-thread warning still reproduces** and is not marked resolved. Owner visual approval remains pending. The original implementation account below is historical, including its then-unavailable-device status.

Date: 1 December 2026. Status: **implemented; awaiting owner visual approval**. The initial five documents informed this module; their audit/inventory findings remain a historical baseline. This report supersedes their discovery implementation status, not their outstanding booking/payment findings.

## What changed

* Home below the hero: compact, adaptive category tiles; one horizontal “Top Professionals & Their Work” rail immediately after categories. Removed the repeated recommended-provider and standalone work shelves, repeated recent activity and duplicate shortcut grid. Requests, search, Saved and Chat remain reachable through the five tabs/profile. No fixture-count/reset panel on the home feed.
* Explore: compact horizontal trade navigation, representative actionable service rows, full-category destination, all subcategories reachable in their category, bilingual service suggestions, provider/company/name search, bounded recent searches and clear action. No server search or simulated latency.
* Results: category/subcategory breadcrumb and selected location carried forward; explicit local-city-only, account type, 4.5+ sample rating and five-year-experience filters; local-first, rating and experience sorts. Apply commits a filter sheet; dismiss leaves current filters intact. Query, chosen service, location, filters, sort and scroll survive provider detail/back in widget tests.
* Discovery cards: stable person/business identity, portrait vs work photography separated, named bookmark control, sample ratings/reviews, experience and locality. Company identities use business icons. Six existing sample projects are joined by owner ID, not provider-name guesses or work IDs sent to profile. No fabricated replacement project when the repository returns no work. The portfolio rail is manually scrollable with next-card visibility and content-driven height.
* Profile entry: exact-ID resolution, unavailable state for missing/deleted IDs, explicit save, sample disclosure, no genuine-looking demo verification, selected service/location forwarded to the existing request entry. Work thumbnails have content-driven height; full work detail uses contain to avoid cropping the repair. Existing booking and contact implementations are otherwise outside this module.
* Profile → **Demo data settings** now contains the existing fictional seed metrics/reset capability and its original seed-only reset confirmation. Central seed generation, user request storage and other-role dashboards were not redesigned.

## Confirmed bug fixes and regression evidence

`test/customer_discovery_phase1a_test.dart` contains ten cases:

| Case | Evidence |
|---|---|
| Invalid/absent provider ID, even with a matching name | Unavailable state; no substitution of first provider. |
| Non-clickable service row → selected task → filtered company → explicit save | Plumbing task opens its correct results; company-3 is saved without losing pre-existing saves; selected company profile, service and location verified. |
| Category View Professionals; guest save | Electrical context retained; guest gets login dialog and performs no saved-ID write. |
| Home location/full catalog/work/profile/Explore | Baner choice reaches Explore; Carpentry/Painting reachable via View All; work and profile resolve the same selected owner. |
| Hindi search/recents/clear/no results | “नल” resolves the local catalog; submitted term offered as recent; unsupported query gives recovery state at 320dp/2× text. |
| Error/retry and invalid category | Injected repository failure has a retry path; invalid category does not show unrelated people. This test caught and fixed a Future-returning setState retry callback. |
| Exact scroll retention; filter dismissal | Results maintain measured offset on detail/back; dismissed Company choice does not affect current results. |
| Hero company keyboard search | Existing field opens matching company results; guest context preserved into profile. Transparent Material added around suggestion actions for ink feedback without changing their visual container. |
| Below-hero content and profile entry at large type | Hindi at 320 and 600 logical px, 2× text: exercised content renders without reported layout exceptions. This does not certify the locked hero at all large-text configurations. |
| Local filtering, bilingual indexing, company query, ordering | Uses original demo records and explicit trade mapping, not translated UI labels as IDs. |

Existing `demo_data_store_test.dart` now checks the 34-record Customer pool, unique IDs and work/provider ownership. Six pictured technicians have stock portraits; other individual records retain initials instead of unrelated project pictures. Existing `customer_workflows_test.dart` still passes. Saved repository now preserves initially seeded favorites when adding an explicitly selected person. No storage-key migration.

## Before/after visual evidence

Widget recordings use actual app fonts and `AppTheme.light`, English/Hindi, 390×844 logical viewport, DPR 1, empty mock preferences, deterministic existing demo seed, reduced motion and the video image fallback. No Android status/navigation bars are synthesized. The same harness recorded the **before** images before UI edits. Below-fold screenshots follow the same upward drag, so their scroll origins can differ with changed content length.

| Surface | English before / after | Hindi before / after |
|---|---|---|
| Home | [Before](customer_phase_1a/before-home-en.png) / [After](customer_phase_1a/after-home-en.png) | [Before](customer_phase_1a/before-home-hi.png) / [After](customer_phase_1a/after-home-hi.png) |
| Categories + showcase | [Before](customer_phase_1a/before-showcase-en.png) / [After](customer_phase_1a/after-showcase-en.png) | [Before](customer_phase_1a/before-showcase-hi.png) / [After](customer_phase_1a/after-showcase-hi.png) |
| Explore | [Before](customer_phase_1a/before-explore-en.png) / [After](customer_phase_1a/after-explore-en.png) | [Before](customer_phase_1a/before-explore-hi.png) / [After](customer_phase_1a/after-explore-hi.png) |
| Search | [After](customer_phase_1a/after-search-en.png) | [After](customer_phase_1a/after-search-hi.png) |
| Task results | [After](customer_phase_1a/after-results-en.png) | [After](customer_phase_1a/after-results-hi.png) |
| Filter/sort sheet | [After](customer_phase_1a/after-filters-en.png) | [After](customer_phase_1a/after-filters-hi.png) |
| Profile entry | [After](customer_phase_1a/after-profile-entry-en.png) | [After](customer_phase_1a/after-profile-entry-hi.png) |

**Comparison observations:** the showcase no longer reserves a fixed 335dp card height or ends in a duplicate recommendation shelf. Explore brings local-first professional rows into the first viewport rather than placing them below a full category grid and eight inert task rows. Category labels wrap; portrait subject framing was corrected after inspecting the rendered profile. Pexels licensing and asset source IDs are recorded in [image sources](../assets/IMAGE_SOURCES.md); these are illustrative photos, not actual provider identity or endorsements.

**Hero preservation check — PASS for recorded fallback frame:** Pillow pixel comparison of rectangle `(0,0,390,253)` in before/after Home images returned no differing pixels in either language. Height formula, video assets/background widget, greeting, location selector, carousel indicators, overlay/edge-to-edge geometry and motion scheduling retained. The existing search field now submits to discovery and its suggestions route to the same category/service selection; unsupported catalog text can open full provider search. The pixel check does not validate physical status-bar composition or actual video playback.

Regenerate **after** captures only:

```sh
flutter test --no-pub --update-goldens --reporter expanded tool/phase1a_capture_test.dart
```

`CAPTURE=before` was used before implementation; archived before images are historical evidence and should not be regenerated from new code.

## Verification results

| Check | Result | Actual evidence |
|---|---|---|
| Dart formatting | **PASS** | Changed Customer, localization, test and capture files formatted. |
| `flutter analyze --no-pub` | **PASS** | No issues found in final run. |
| `flutter test --no-pub --reporter expanded` | **PASS** | All **221** tests passed, including ten new discovery tests and existing cross-role/compact Hindi tests. |
| Capture harness | **PASS** | Two language scenarios, 20 retained PNGs: six before and fourteen after. |
| `flutter build apk --debug --no-pub` | **PASS** | `build/app/outputs/flutter-apk/app-debug.apk` built. |
| Android device / emulator availability | **NOT VERIFIED** for UI | `adb devices -l` returned an empty list before edits and at final check; `flutter emulators` found no emulator sources. |
| APK installation, physical EN/HI screens, Android runtime logcat | **NOT VERIFIED** | No authorized connected Android target. No install, logcat-clean or physical PASS claimed. |
| TalkBack, physical touch, keyboard/video lifecycle, cold restart and frame timing | **NOT VERIFIED** | Widget semantics/interaction and mock persistence are not physical accessibility or performance certification. |

Final debug APK SHA-256:

`2e3a3daeb8d7b6ef7a098255a07293cb9ca841abcd2af5cb38c03519b51c0d6d`

Earlier intermediate failures were resolved: obsolete ten-provider expectation, retry callback returning a Future, test back-button lookup on explicit IconButtons, and test scroll measurement before ensureVisible repositioned the list. New negative-path tests also exposed invisible suggestion ink under a decorated container; transparent Material resolved it. Final tests report no exceptions in exercised cases; no universal “no overflow” claim is made for untested states.

## File manifest

Relative to the project root:

* New: `lib/features/customer/domain/discovery_index.dart`; `lib/features/customer/presentation/discovery_home_body.dart`; `lib/features/customer/presentation/discovery_widgets.dart`.
* Updated discovery data: `lib/features/customer/domain/customer_discovery_models.dart` (optional work owner ID); `lib/features/customer/data/customer_discovery_repository.dart`; `lib/features/customer/data/saved_professionals_repository.dart`.
* Updated Customer presentation: `individual_customer_dashboard.dart`, `customer_marketplace_home.dart`, `customer_explore_screen.dart`, `individual_customer_profile_screen.dart`, `screens/customer_screen_shells.dart` under `lib/features/customer/presentation/`. Legacy category/results constructor names are exported for existing callers; old dead category/save-first layouts removed.
* Localization: `lib/l10n/app_en.arb`, `app_hi.arb`; regenerated `app_localizations.dart`, `app_localizations_en.dart`, `app_localizations_hi.dart`.
* Photography: `assets/images/demo_portrait_220453.jpg`, `demo_portrait_774909.jpg`, `demo_portrait_2379004.jpg`, `demo_portrait_1239291.jpg`, `demo_portrait_614810.jpg`, `demo_portrait_415829.jpg`; `assets/IMAGE_SOURCES.md`.
* QA: `test/customer_discovery_phase1a_test.dart`, `test/demo_data_store_test.dart`, `tool/phase1a_capture_test.dart`, `docs/customer_phase_1a/*.png`.
* Documentation: this report and `docs/CUSTOMER_UI_IMPLEMENTATION_PLAN.md`.

## Limits and approval gate

City filtering compares the selected address's city against demo provider locality. It does not validate service areas, arrival distance, schedules or live availability; all-city results retain their true seed city. Some category/service combinations have no sample professionals; a truthful empty state is preferable to inserting unrelated providers. Full catalog contains eight categories and all original subcategories; the Home grid features the original six, View All exposes all eight. Recent queries are locally persisted per demo account/guest key, while saved IDs retain the legacy local-demo key. Search state persists on detail/back, not as a production cross-device saved search.

The existing request form still has the separately documented attachment/date/type issues; Contact still enters the local inbox; quote/booking lifecycle is absent. Fresh-seed cancellation remains the known unmodifiable-list defect in the upcoming lifecycle module. Those flows were not implemented or certified in Phase 1A. No payments, API calls, verification, real ratings, email delivery or tracking were fabricated.

**Owner review:** inspect the EN/HI Home, showcase, Explore, results and filter images, then verify the APK on Android when available. Accept or request visual adjustments to this module before beginning the next Customer module. Automated checks and a build do not establish world-class product quality.
