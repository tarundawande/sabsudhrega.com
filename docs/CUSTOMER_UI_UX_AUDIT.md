# Customer experience: decision brief • 1 December 2026

**Recommendation: approve a task-first marketplace below the existing hero, starting with trustworthy discovery.** A customer should be able to answer three questions before submitting: *Is this the right service? Who will do it? Am I requesting a price or committing to a booking?* The current UI answers the first inconsistently and does not connect the third to a quote. A smaller card alone cannot fix that.

## What the evidence supports

Static review follows Flutter constructors/callbacks from `IndividualCustomerDashboard`, including shared auth, legal and operations routes reached as Customer. [Interaction inventory](CUSTOMER_SCREEN_INVENTORY.md) identifies source classes, states and missing links; [journey](CUSTOMER_JOURNEY_MAP.md) follows those links across modules. Historical Android captures supplement source reading. No moderated sessions, conversion analytics, timed journeys, network benchmarks or new physical-device results. Prior tests are regression evidence, not design validation.

| Before-design evidence | What to compare |
|---|---|
| [Approved compact hero](../device_screenshots/300_customer_compact_edge_to_edge_hero.png), [search](../device_screenshots/299_customer_hero_search_final_en.png), [Hindi predecessor](../device_screenshots/294_customer_original_layout_hero_hi.png) | Physical status icons over video, location and search inside the image. Use 300 for geometry, not the older search frame. |
| [Below-fold professional card](../device_screenshots/303_customer_professionals_final.png) | Work-photo avatar, arms cropped in project photo, “Mumbai, Mumbai”, same provider repeated in Recommended, unused space below disclosure. Next card peek works. Historical metrics placement differs from current source (`customer_marketplace_home.dart:332`); don't use it as today's section order. |
| [Profile editor](../device_screenshots/176_customer_profile_editor_fixed.png), [restored profile](../device_screenshots/178_customer_profile_after_restart.png), [device log](DEVICE_VERIFICATION_2026-11-23.md) | Existing local editing/restoration to preserve. Historical passes apply only to named build/role/flow. |

Physical Android baseline **NOT VERIFIED this session**: `adb devices -l` returned no devices; `flutter emulators` found no emulator sources. Flutter listed desktop/web and wireless iPhones, not an Android test target. No fresh Android screenshots. Recapture on the intended debug build before each module; do not substitute corporate PDFs or iOS/desktop for Android Customer evidence.

**Fresh rendered baseline:** [16 PNGs](customer_baseline/) from current Flutter widgets: Explore, Requests, request form, requirement detail, chat, profile, notifications and saved professionals in English and Hindi. Method: isolated `MaterialApp`, actual `AppTheme.light`, app fonts, locale delegates, mock empty preferences and built-in fixtures; 360×800, DPR 1, default text scale, first viewport, no system bars or dashboard chrome. Profile is the no-account fallback; request detail is REQ-1001. All 16 capture cases rendered and wrote PNGs. This verifies recording only, not navigation or device behavior. Compare [Hindi Explore](customer_baseline/explore-hi.png) (filters below first viewport), [Hindi request form](customer_baseline/request-form-hi.png) (English Next), and [Hindi alerts](customer_baseline/notifications-hi.png) (English fixture copy).

## External research ledger

Public first-party product pages, publisher descriptions and guidance consulted 1 Dec 2026. Observations are about the cited material, not hands-on use of competitors' signed-in apps. Recommendations are our own; no assets imported.

| Source | Observed pattern or guidance | Decision for SabSudhrega |
|---|---|---|
| [Urban Company, Pune](https://www.urbancompany.com/pune) | Address + service search, trade categories, then bookable tasks showing duration and starting price. | Use categories for browsing and specific task rows for action. Say “Quote required” when scope is unknown; no invented estimate. |
| [Airbnb, using filters](https://www.airbnb.com/help/article/479) | Destination starts search; refinements include price range, booking options, accessibility and host language. | Keep location/query in context; scope filters to provider results and make them reversible. |
| [Uber, how to ride](https://www.uber.com/us/en/ride/how-it-works/) | Confirm pickup, match identity, follow arrival, then pay and rate. Price estimate precedes confirmation. | Show provider, location and commitment explicitly; show last known event instead of a simulated moving map. |
| [Swiggy, publisher metadata](https://itunes.apple.com/lookup?id=989540920&country=in) | Separates food, groceries and dining by intent; describes order updates and ETA. City site yielded no readable body. | An active job deserves one resume row, separate from browsing. No ETA without a source. |
| [Zomato, Pune](https://www.zomato.com/pune) | Repeated result fields include type, rating, price, locality and distance; active refinements such as Open Now sit near listings. | Fix field order across provider cards; omit unavailable distance and never imply local availability from seed order. |
| [Taskrabbit, how it works](https://www.taskrabbit.com/how-it-works) | Choose task and location, compare skills/rates/reviews, chat with chosen person, then book. | Put scope, price basis and relevant portfolio before request; chat must identify the intended recipient. |
| [Thumbtack, publisher metadata](https://itunes.apple.com/lookup?id=852703300&country=us) | Description distinguishes local pro discovery, estimates, quote comparison, business details and messaging. Website text unavailable. | Distinguish person from company; compare itemized quotes for the same requirement rather than ranking by stars alone. |
| [Apple HIG, accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility) ([structured source](https://developer.apple.com/tutorials/data/design/human-interface-guidelines/accessibility.json)) | Platform accessibility guidance for readable, perceivable interaction. | Test layouts with enlarged text and screen reader; never make color the sole indication of completion. |
| [Material 3 search](https://m3.material.io/components/search/overview), [Android's component example](https://developer.android.com/develop/ui/compose/components/search-bar) | Official example separates query, expanded suggestions, selection and traversal order. | Preserve the approved input; unify the destinations and preserve query/filter/focus on return. |

## Priorities and quality assessment

**Reproduced functional defect — cancellation, FAIL (repository test, not physical):** start with `SharedPreferences.setMockInitialValues({})`; call `DemoCustomerRequestRepository().updateStatus('REQ-1001', RequestStatus.cancelled)` before submitting any new request. Expected: saved cancelled record. Actual: `Unsupported operation: Cannot modify an unmodifiable list` at `customer_request_repository.dart:174`. The initial seed at line 26 is const. The three existing `customer_workflows_test.dart` cases passed in the same run: their cancellation case first submits a record, which changes the storage path. Escalate the underlying defect for separate authorization; a confirmation dialog alone will not repair it.

Biggest risks: wrong provider/guest context; fictional trust signals separated from demo labels; attachment counter and preferences that imply more than they do; no request-to-quote-to-booking chain. Next: unreachable services, duplicated browse/history menus, home scroll cost, Hindi literals and error/empty confusion. Fixed heights and ellipses are **layout risks**, not claims of observed Hindi overflow. `IndexedStack` initializes all five pages and lists in Home/Explore eagerly build many cards; performance requires a profile trace, not a guessed FPS.

**Scoring method:** evidence coverage /10, not subjective decimal ratings. One point per dimension with positive evidence of a usable baseline: V visual hierarchy, U usability, N correct destination, F functional completeness for the named local task, A accessible interaction, R adaptive layout, P bounded/lazy rendering, L localization, E recovery, B repository/integration boundary. `+` supported, `−` concrete deficiency, `?` not sufficiently demonstrated; only `+` earns a point. A `?` is a verification gap, not a measured failure. Grouped surfaces share evidence; no claim of production readiness.

|Customer module | V U N F A R P L E B | /10 | Evidence or limiting finding |
|---|---|---:|---|
|Entry, registration, review | ? + + + ? ? ? + + + |6|Verified-contact fields, address validation, review/edit and draft handling; demo auth only.|
|Approved hero/location | + + + + + + ? + ? − |7|300/299, responsive clamp, reduced-motion test; address persistence mixed into widget.|
|Home below hero | − − − + ? − − + − + |3|Browse available; repeated datasets, work ID as provider ID, 335dp carousel.|
|Explore/category/search/filter | + − − − ? + − + − + |4|Separate result groups, bilingual category matching, adaptive `WorkspaceGrid`; inert service row and unscoped results.|
|Provider, gallery and reviews | + − − − ? − ? + − + |3|Both types rendered, visible portfolio/demo review; fallback can substitute first professional; no rating submission.|
|Saved | + − − − ? ? + + − + |4|Lazy rows and remove persistence; rows have no profile action.|
|Request/address/schedule/review | + − + − ? ? ? − − + |3|Stepper submits pending ID; fixed November dates, invented photo count and no busy/error recovery.|
|My Requests, history, tracking/cancel | + + − − ? ? + − − + |4|Status tabs and lazy list; history alias, immediate cancellation, English timeline and no reschedule.|
|Quotation/booking confirmation | ? − − − ? ? ? ? − − |0|No Customer quote review/accept route from requirement detail. No visual score inferred.|
|Chat | + + − + ? ? + − − + |5|Local send/read and lazy bubbles; profile opens inbox, not selected thread.|
|Notifications | + + − − ? ? ? − − − |2|Tap marks one of three English fixtures read, screen state only.|
|Invoices/detail/PDF | + + + + ? ? + + − + |7|Role-scoped list, preview from row, local PDF generation; share/print are OS actions, no verified direct download.|
|Payments/receipts/reports/completion | ? − − − ? ? ? ? − + |1|Shared records/services exist; no linked Customer settlement or work-confirmation journey.|
|Profile/edit/addresses | + + + + ? ? + − − + |6|Dedicated editor and lazy address rows, historic persistence; English address dialog.|
|Preferences/privacy | ? − − − ? ? ? − − − |0|Privacy opens unrelated switches; save snackbar without durable write. Locale selector is separate and functional.|
|Help/about/legal/grievance | + − − − ? ? ? + + − |3|Readable policy destinations, explicit complaint-not-connected feedback; three profile options open same hub.|

Next decision: [design system](CUSTOMER_DESIGN_SYSTEM.md) and [sequenced acceptance plan](CUSTOMER_UI_IMPLEMENTATION_PLAN.md). No app changes proposed for approval by implication; the owner approves the first module explicitly.
