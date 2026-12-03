# Phase 1A final UX refinement — evidence and outstanding decisions

1 December 2026. **Search/keyboard corrections implemented and physically retested; owner visual approval remains pending.** The native MediaCodec warning is investigated but still reproducible. It is not reported as fixed or as a clean-runtime PASS.

## Corrections and design lock

1. **Safe suggestion surface.** Removed suggestions from the hero's bottom-aligned tagline/search Column. They now occupy a separate, bounded, scrollable Material surface immediately below the hero. The panel's available height accounts for keyboard insets. The field has zero automatic scroll padding; suggestion taps belong to its tap region, so dismissing focus cannot remove a row before its tap completes. Nothing is inserted above the hero or inside its approved typography/layout.
2. **Shared deterministic relevance.** `discovery_search.dart` supplies normalization, exact/word/prefix scores, bilingual category/service aliases and ranked suggestions to both Home and Explore. “AC” does not match an interior fragment of “machine” or “facility”. Explicit AC tasks precede category expansions. Provider literal skills outrank category-only expansions; cards show the skill matching the selected category/query instead of an unrelated first skill. Location, selected category/service, type and sort remain constraints. Explicit user-selected sort still takes precedence over default relevance.
3. **English/Hindi/Hinglish.** Normalizes A/C, एसी / ए सी, servicing, सर्विस, सफाई/safai and मरम्मत; supports controlled category terms such as bijli/बिजली, nal/plumber/प्लंबर and thanda. “ac thanda nahi” resolves the cooling/gas task in tests. This is a finite local vocabulary, not machine translation, fuzzy server search or a production search engine.
4. **Focus ownership.** Explore has an explicit focus node. Submission, opening a category/service, filters, profile or another dashboard tab dismisses focus without clearing query or scroll. Home dismisses focus before pushing results. Android Back first closes the IME; the next Back closes the suggestion surface while retaining Home and the query. Selecting a service carries the query into results along with location/category/service.
5. **Video ownership.** Replaced overlapping ad-hoc loads with one serialized `HeroVideoSession`. A generation guard rejects stale initializations, including changes during `setLooping`. Operations and disposal are sequenced; a controller initialized after navigation/backgrounding is not allowed to autoplay. Route visibility, active tab and app lifecycle gate playback and existing timers. Returning resumes the retained player; navigating away does not create a new player unnecessarily. No extra preloaded decoder cache or dependency upgrade was introduced.

### Locked appearance evidence

Existing video assets, full-bleed background, status overlay, hero height calculation, greeting, location selector, search decoration/type, rounded corners, video carousel/dots and transition durations retained. The separately positioned suggestion surface is the authorized interaction correction.

Both English/Hindi fallback-frame comparisons between the original Phase 1A Home and final Home returned **no differing pixels** in `(0,0,390,253)`. Regression tests also compare the hero and field rectangles before/after typing and a 300px keyboard inset. Physical images show the greeting, tagline and search remaining in their normal positions while suggestions render below the hero. Frame comparisons do not certify every dynamic video frame or every system font configuration.

## Verification and build

| Check | Actual result |
|---|---|
| `dart format` on modified files | **PASS** |
| `flutter analyze --no-pub` | **PASS**, no issues |
| `flutter test --no-pub --reporter expanded` | **PASS**, **230 tests**; [retained output](automated_tests.txt) |
| New search regressions | **PASS**, six cases: token relevance, bilingual/Hinglish ranking, provider/context bounds, EN/HI layout + keyboard/back, profile focus and submission |
| New video regressions | **PASS**, three cases: rapid selection during delayed init, background-before-init/resume, dispose-during-init; obsolete players never play, each fake disposed once |
| Final capture harness | **PASS**, 14 current EN/HI widget renders in [widget/](widget/), recorded separately from original before/after evidence |
| `flutter build apk --debug --no-pub` | **PASS** |
| `adb install -r` on RMX3945 | **PASS**, existing application data retained |
| Physical safe suggestions + relevance | **PASS for exercised EN/HI states**, AC servicing/installation precede cooling-category entries, no washing-machine suggestion |
| Physical profile/back/query/filter behavior | **PASS**, query, category, location and company/rating refinements retained; no keyboard reopened on return |
| Physical Android Back | **PASS**, recorded successive keyboard-dismiss and suggestions-dismiss states; query stays AC, Customer Home remains |
| Physical English/Hindi/Hinglish | **PASS for captured cases**, `bijli` offers electrical category/tasks in Hindi and carries query/Baner into the category screen |
| Video app background/foreground, manual carousel, tab and route navigation | **PASS for visible navigation/resume**, no observed crash; native warnings remain below |
| Fatal Flutter/layout failures in final process log | No `FATAL EXCEPTION`, `FlutterError`, `RenderFlex`, `E/flutter` or unhandled exception marker found; **limited to recorded process/window** |
| MediaCodec dead-thread warning | **FAIL / remains reproducible** on native release; not hidden or claimed resolved |
| Physical TalkBack, enlarged text matrix, frame-time/CPU/memory benchmark | **NOT VERIFIED** in this refinement |

Final APK: `build/app/outputs/flutter-apk/app-debug.apk`.

SHA-256: `b67a47de443b559ae01178461f1fee95d14a0a252472f880059c7b42366db888`.

RMX3945: Android 16, serial `TCLFDURWQONVDQYL`, 720×1604, existing density override 272 (physical 320), system font scale 1.0. Neither setting was changed. The existing Demo Customer session, Baner address and all four previous saved entries remained after the replacement install. No uninstall, data clear or central seed reset. No new provider save was required for this retest.

## Physical screenshot guide

Final build screenshots are unedited captures in [device/](device/); 25 files. Use the original 39 [device-review captures](../device_review/DEVICE_REVIEW.md) as the before baseline.

| State | English | Hindi |
|---|---|---|
| Normal Home | [01](device/01_home_en.png), [final 25](device/25_final_home_en.png) | [13](device/13_home_hi.png) |
| AC suggestions, keyboard visible | [02](device/02_ac_keyboard_en.png) | [14](device/14_ac_keyboard_hi.png) |
| AC suggestions, keyboard dismissed | [03](device/03_ac_suggestions_en.png) | [15](device/15_ac_suggestions_hi.png) |
| AC task results + query/location | [04](device/04_ac_results_en.png) | [16](device/16_ac_results_hi.png) |
| Profile opened from focused results | [05](device/05_profile_keyboard_dismissed_en.png) | Return retested below |
| Return without keyboard | [06](device/06_return_no_keyboard_en.png) | [17](device/17_return_no_keyboard_hi.png) |
| Filters, retained query/context | [07](device/07_filters_en.png), [08](device/08_filtered_context_en.png), [09](device/09_filter_return_en.png) | Original Hindi filter layout unchanged |
| Home after results Back | [10](device/10_home_return_en.png) | [21–23](device/23_back_suggestions_closed_hi.png) show explicit two-step Back |
| Carousel/background-return smoke | [11](device/11_manual_carousel_en.png), [12](device/12_foreground_resume_en.png) | Same lifecycle implementation |
| Hinglish in Hindi UI | — | [18](device/18_hinglish_bijli_keyboard_hi.png), [19](device/19_hinglish_category_context_hi.png) |
| Sequential Android Back | — | [21 typing](device/21_back_test_query_hi.png), [22 IME closed](device/22_back_keyboard_closed_hi.png), [23 suggestions closed/query retained](device/23_back_suggestions_closed_hi.png) |
| Existing saved records retained | — | [24](device/24_saved_preserved_hi.png) |

Capture 20 is an earlier general Back smoke frame; 21–23 are the explicit state-by-state query-retention evidence. Native Devanagari keyboard entry was not injected through ADB; native-script lookup is covered by unit/widget regressions. The local keyboard was used to enter AC and bijli in the Hindi interface.

## MediaCodec investigation — limits of the fix

The old implementation could initialize several players concurrently, compare only an index (insufficient when cycling back to the same index), resume playback while Home was not the active tab, and continue operations after a route/lifecycle change. These were confirmed code ownership defects and are now regression-tested. One current controller and pending serialized operation chain replace that behavior.

The final phone log nevertheless contains `W LegacyMessageQueue` with `android.media.MediaCodec.postEventFromNative` attempting to post to a retired `MediaCodec$EventHandler` thread (e.g. final log lines 711–817, around 18:54:27). This is a native callback after codec release. No Flutter stack or Java fatal crash was seen. The captures demonstrate usable return/playback, not proof that Android's codec callback issue is eliminated. No arbitrary release delays, suppressed logs, extra three-player cache, plugin patch or visual workaround was added to mask it. Further platform/player investigation remains an engineering follow-up before declaring a clean production lifecycle.

[runtime_final.txt](device/runtime_final.txt) was continuously collected for final app PID 12604 through the physical scenarios, rather than relying on a small ring-buffer dump. [runtime_continuous.txt](device/runtime_continuous.txt) is the earlier diagnostic candidate's log (PID 10914); it is not final-build acceptance evidence. Final runtime log collection was stopped after the review; app remains running.

## Review of all 39 earlier physical captures

All 39 were inspected in five contact sheets, with the affected search/profile images also inspected full-size. No unrelated visual redesign was applied.

| Earlier captures | Inspection and additional proposal for owner approval |
|---|---|
| 01–03, 17–18, 20, 32, 39 | Hero baseline remains distinctive; below-hero section rhythm and first-card alignment are consistent. Partial next card is an affordance, not a clipped full card. Some project photography is loosely related/cropped to hands; propose more task-specific project photography with approved rights/crops later. No asset changed. |
| 04, 21 | Full-category icon family is consistent. “All categories” appears both as page heading and section label; propose removing that repetition only with owner agreement. Short eight-category screen naturally leaves unused lower space. |
| 05–09, 11, 22–25, 27 | Task labels and filter/selection boundaries are readable. One-result pages contain considerable lower-page whitespace but do not stretch the card. Propose moving the existing request action below comparison results during the later request module; no booking/CTA restructuring here. |
| 10, 14, 26, 31 | Profile header stacks identity, demo disclosure, save and quote on separate rows. Propose a compact, aligned identity/actions block later; do not independently redesign the profile. Company no-work empty state is honest. |
| 12–13, 15, 28–29 | Explore margins and icon treatment are consistent; search results previously restored focus. Focus correction is implemented. Fixture trade names and some content remain English under Hindi; full content localization needs the next approved content pass. |
| 16, 30, 34 | Saved rows have comfortable spacing and functional open/remove actions but use initials while discovery uses portraits/business icons. Propose the same identity treatment later; no Saved redesign performed. |
| 19, 35–36 | Confirmed suggestion displacement, accidental substring relevance and mixed-language suggestion subtitle. Corrected by external safe surface and shared matcher; subtitle now follows selected UI language. |
| 33 | Contain mode preserves the complete work photograph but can leave side gutters. Propose zoomable, multi-image portfolio detail during the profile module rather than cropping away the work. |
| 37–38 | Location sheet labels and selected state are readable; selected address propagates into discovery. No location UI or GPS contract changed. |

Typography hierarchy, white/blue palette, main gutters, bookmark family and button alignment were retained. New suggestion rows use standard ListTile touch surfaces (at least 48 logical px) and existing text styles. No blanket contrast, screen-reader or large-text physical certification is inferred from screenshots. No perfect quality score is awarded.

## Changed source and next gate

* New `lib/features/customer/domain/discovery_search.dart` and `presentation/hero_video_session.dart`.
* Updated Customer `domain/discovery_index.dart`, `presentation/customer_marketplace_home.dart`, `customer_explore_screen.dart`, `individual_customer_dashboard.dart`.
* New `test/customer_search_refinement_test.dart` and `test/hero_video_session_test.dart`.
* Capture harness now accepts a separate OUTPUT directory; earlier visual evidence is preserved.
* Implementation/device reports and roadmap reference this refinement.

No Phase 1B, other-dashboard, booking/payment or backend work. **Owner visual approval is required; the unresolved native warning is explicitly part of the handoff.** Review the updated safe-search captures before approving appearance. Further visual proposals above await owner feedback.
