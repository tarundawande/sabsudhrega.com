# Phase 1A — physical Android owner review

**Refinement follow-up:** [Final UX evidence and updated screenshots](../final_refinement/FINAL_UX_REFINEMENT.md) supersede the earlier search/keyboard FAILs below. Final APK `b67a47de443b559ae01178461f1fee95d14a0a252472f880059c7b42366db888` was installed with `-r`; existing records retained. EN/HI safe suggestions, AC relevance, focused-profile Back and context retention were physically retested. The native MediaCodec warning remains reproducible; no clean-runtime claim. The 39 original captures and findings below are preserved as before evidence, and final visual approval is still pending.

1 December 2026, approximately 18:00–18:15 IST. **Visual approval remains pending. No application source, UI, hero, assets or backend changes were made in this review.**

## Installation and preserved data

* ADB: RMX3945, serial `TCLFDURWQONVDQYL`, Android 16, 720×1604 physical pixels.
* Installed the already completed Phase 1A debug APK using `adb -s TCLFDURWQONVDQYL install -r build/app/outputs/flutter-apk/app-debug.apk`: **Success**. No uninstall, package data clear or seed reset.
* APK SHA-256: `2e3a3daeb8d7b6ef7a098255a07293cb9ca841abcd2af5cb38c03519b51c0d6d` — matches the completed implementation report.
* Signed in with the existing Demo Customer account. Previously saved Baner location, Hindi locale and two non-seed local requests were present after installation. Seeded saved Aarav/Ananya entries remained. Review explicitly added **Vikram Deshmukh 1** and **Vikram Services India** to Saved; no prior saved records were removed.
* Session, selected language and saved providers were observed after force-stop/relaunch. Final state: **English Customer Home, Baner, Pune**, search empty, keyboard closed.

## Physical screenshot index

All PNGs here are unedited ADB screencaps of the actual phone, not widget renders. Some show different video frames or carousel positions. There are **39 captures**. Start with the following pairs:

| Requested surface | English | Hindi |
|---|---|---|
| Home + approved video hero | [17](17_home_en.png), [final 39](39_final_customer_home_en.png) | [01](01_home_hi.png) |
| Service Categories | [18](18_categories_en.png) | [02](02_categories_hi.png) |
| Top Professionals & Their Work | [20](20_professional_work_en.png) | [03](03_professional_work_hi.png) |
| All Categories | [21](21_all_categories_en.png) | [04](04_all_categories_hi.png) |
| Service Subcategories | [22](22_subcategories_en.png) | [05](05_subcategories_hi.png) |
| Explore | [28](28_explore_en.png) | [12](12_explore_hi.png) |
| Search suggestions in Explore | [29](29_search_suggestions_en.png) | [13](13_search_suggestions_hi.png) |
| Hero search state | [19](19_hero_suggestions_en.png) | [35](35_hero_suggestions_hi.png), [36](36_hero_catalog_suggestions_hi.png) |
| Service results | [23](23_results_en.png) | [06](06_results_hi.png) |
| Filters and sorting sheet | [24](24_filters_sorting_en.png) | [07](07_filters_hi.png) |
| Filtered professional listing | [25](25_professional_listing_en.png) | [08](08_filtered_listing_hi.png) |
| Individual profile | [26](26_individual_profile_en.png) | [14](14_individual_profile_hi.png) |
| Company profile | English individual-profile capture above; company detail captured in Hindi | [10](10_company_profile_hi.png) |
| Saved Professionals | [30](30_saved_professionals_en.png), [after restart 34](34_saved_after_restart_en.png) | [16](16_saved_professionals_hi.png) |

Additional evidence: explicit company save [09](09_saved_company_hi.png); retained filter/category/location [11](11_context_retained_hi.png) and [27](27_context_retained_en.png); retained search query on back [15](15_search_context_return_hi.png); Saved → exact individual profile [31](31_saved_to_exact_profile_en.png); restored Home [32](32_restored_home_en.png); correct showcase work owner [33](33_view_work_en.png); location sheet [37](37_location_selector_en.png) and Kothrud propagation into Explore [38](38_location_propagated_en.png). Restored the starting Baner location afterward.

## Actual results

| Verification | Result | Evidence / boundary |
|---|---|---|
| In-place APK installation | **PASS** | ADB Success, same APK hash; pre-existing local requests and saved entries remained. |
| Customer login and Home | **PASS** | Existing demo identity shown; no other-role dashboard used. |
| Home hero playback/pagination and categories | **PASS for observed session** | Multiple video frames, greeting/page changes, edge-to-edge status-bar composition. No full video lifecycle/performance certification. |
| Home ↔ Explore | **PASS** | Tabs switched to their named screens, location propagated; search persisted in Explore across tabs. |
| All Categories and subcategory navigation | **PASS** | All eight categories visible; Plumbing → Tap & leak repair → correct breadcrumb/results. |
| Filters/sort apply and return context | **PASS** | Hindi Company + Highest rating and English Individual + Most experienced retained after profile/back, along with Baner/category/service. |
| Search query and selected provider | **PASS for exercised queries** | Plumbing results open Vikram Deshmukh 1 or Vikram Services India as selected, rather than first provider; Plumbing text retained on return. English text was entered in both UI locales. Native Devanagari query entry was not physically exercised. |
| Explicit save, Saved navigation and persistence | **PASS** | Named bookmark feedback; individual and company both in Saved; entries remained after relaunch; Saved row opened the named individual. |
| Work navigation | **PASS** | Electrical showcase opened Electrical Repair for Ananya Iyer 1. |
| English/Hindi reading/layout baseline | **PASS for inspected non-search-hero states** | Categories, listings, sheets, profile entry and Saved labels readable in captures at current phone text scale. Fixture names/trades/work text remain partly English. |
| Hero active-search layout and relevance | **FAIL / owner feedback needed** | See issues below; no correction made. |
| Fatal crash or RenderFlex in collected app-process log | **PASS for captured log window only** | No matching fatal/FlutterError/RenderFlex/overflow/unhandled markers in `runtime_live.txt`; codec warnings are present and explicitly excluded from a clean-runtime claim. |
| Physical enlarged text, TalkBack and benchmarked scrolling | **NOT VERIFIED** | No changes to phone accessibility settings; this pass is the current physical layout/navigation review. |

## Issues observed — recorded, not redesigned

1. **Hero suggestions can crowd or displace content into the status-bar area.** In [19](19_hero_suggestions_en.png) and [36](36_hero_catalog_suggestions_hi.png), active suggestions leave the tagline close to/over the system status text; lower suggestions are only partly visible in the bounded panel. Normal empty-search Home is readable. The approved hero is untouched. Owner should review this interaction separately before authorizing a fix.
2. **“AC” produces a weak substring match.** Washing machine appears first because “machine” contains “ac”; AC & Cooling is lower in the small suggestion viewport. In Hindi, English “Plumbing” in the hero offers Search all results rather than the localized category suggestion ([35](35_hero_suggestions_hi.png)); Explore handles that English query. Relevance and cross-language consistency need feedback, not an assumed PASS.
3. **Keyboard reopens on some returns.** When a focused search screen is revealed after provider/category back navigation, the query is preserved but the keyboard can return. It obscures the lower screen until dismissed. Subsequent bottom-tab taps during that state target the keyboard, not the app tab. Captures [15](15_search_context_return_hi.png) and [27](27_context_retained_en.png) were taken after dismissing it where necessary.
4. **Runtime warning:** collected app-process log has repeated `W LegacyMessageQueue: java.lang.IllegalStateException ... android.media.MediaCodec$EventHandler ... sending message to a Handler on a dead thread` around media transitions (e.g. log lines 108, 229 and 338). No visible crash occurred. This is an unresolved warning, not proof of a Flutter layout crash or a verified clean video lifecycle.
5. **Density/whitespace review:** category margins and the first full showcase card appear consistent in the inspected EN/HI captures; no overflow stripe or clipped label was seen on that full card. The next-card partial peek is intentional horizontal scrolling. One/two-result screens leave substantial unused lower-screen space ([23](23_results_en.png), [25](25_professional_listing_en.png)); the profile's centered identity/save/quote stack is visibly taller than a listing. These are visual approval decisions, not evidence of complete premium quality. Scrolling the Home content also scrolls the hero behind the status area, so scrolled showcase shots are not the top-of-page hero baseline.
6. **Localization boundary:** provider specializations, project names, locations and sample review fixture copy remain partly English in Hindi mode. This is visible evidence, not a complete localization PASS.

## Log provenance and final handoff

`runtime_logcat.txt` is an empty tag-filtered buffered dump and is **not sufficient evidence** for a whole-session runtime PASS. The phone's main/system buffers are only 256 KiB and churn quickly. `runtime_live.txt` is a non-empty app-process PID 22266 collection, including retained entries from that process and a live Home → Explore → scroll → Home smoke sequence. It contains the codec warnings above. Earlier process history is not fully retained.

No UI fixes, rebuild, Phase 1B, backend work or other-dashboard changes occurred. Open this directory in Finder for owner review. Keep the app on Customer Home; owner visual approval is still required before any redesign or next module.
