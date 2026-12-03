# RMX3945 Device Verification

Device: RMX3945, serial `TCLFDURWQONVDQYL`, Android 16/API 36.

## APK and Authentication

- Installed `app-release.apk` was launched first.
- Correct customer demo mobile and OTP reached OTP verification, but release
  authentication displayed `Demo authentication is disabled in this build.`.
- This is intentional in source: `DemoAccountRepository.isDemoAuthEnabled` is
  gated by `kDebugMode`.
- Existing `app-debug.apk` was installed without rebuilding initially so the
  four local demo accounts could be exercised.

## Confirmed Physical Results

| Area | Result |
| --- | --- |
| English launch | PASS |
| Release demo authentication | FAIL: intentionally disabled in release build |
| Customer login/dashboard/profile | PASS |
| Customer invoices/search/detail | PASS |
| Technician login/dashboard/profile | PASS before the follow-up attempt |
| Technician AMC before fix | FAIL: Flutter red error screen |
| Technician AMC after fix | NOT VERIFIED: device interaction was interrupted |
| Company dashboard | NOT VERIFIED |
| Corporate dashboard | NOT VERIFIED |
| GST, payments, receipts, work reports, documents | NOT VERIFIED |
| Hindi layout | NOT VERIFIED |
| Restart persistence | NOT VERIFIED |
| RenderFlex/runtime scan | PASS for collected logs; AMC assertion was observed before the fix |

- English launch screen rendered correctly.
- Customer demo login rendered the customer dashboard correctly.
- Customer profile rendered correctly.
- Customer invoices rendered distinct records, search filtered records, and
  invoice detail opened with demo/GST content.
- Technician demo login rendered the technician dashboard correctly.
- Technician profile rendered correctly.
- Technician `AMC / Service Contracts` initially showed a Flutter red error
  screen. Root cause was a `TabBar`/`TabBarView` without a
  `DefaultTabController` in `OperationsHubScreen`.
- Fixed by adding the minimal `DefaultTabController(length: 4)` wrapper.
- Analyzer, focused tests, and debug APK build passed after the fix.

## Current Blocker

After reinstalling the fixed debug APK, the phone entered Android Doze with
`mWakefulness=Dozing` and retained `NotificationShade` as `mCurrentFocus` while
the Flutter activity remained the focused app. Relaunch, Back, power/wake input,
swipe, and `cmd statusbar collapse` did not restore the app display. The screen
capture remained black, so post-fix physical retesting and the remaining role,
Hindi, persistence, and screenshot coverage are `NOT VERIFIED`.

## Follow-up QA Attempt

- ADB initially reported no connected device. Restarting only the ADB server
  restored the authorized USB connection.
- The device was initially awake, but an Instagram transparent modal activity
  had focus. Home plus an explicit SabSudhrega activity launch restored the
  app.
- The device later returned to `NotificationShade` focus. A swipe-up gesture
  successfully collapsed it once and SabSudhrega's launch screen rendered.
- During the next scripted login attempt, an unrelated WhatsApp call screen
  took foreground focus. It was closed using its visible hang-up control.
- SabSudhrega could be relaunched again, but the subsequent scripted technician
  login did not reach a dashboard reliably. No post-fix AMC result is claimed.
- Final observed state: `mWakefulness=Awake`, but `NotificationShade` was again
  the current window and the launcher was the focused app. No Flutter runtime
  exception or `RenderFlex overflow` appeared in the collected logcat output
  during this follow-up attempt.

## Latest QA Results

| Area | Result | Evidence |
| --- | --- | --- |
| Technician dashboard/login | PASS | `device_screenshots/47_technician_dashboard_verified.png` |
| Technician AMC Contracts after fix | PASS | `device_screenshots/48_technician_amc_retest_pass.png` |
| Technician Work Orders tab | PASS | `device_screenshots/49_technician_work_orders.png` |
| Technician Billing tab | PASS | `device_screenshots/50_technician_billing.png` |
| Technician Email Outbox tab | PASS | `device_screenshots/51_technician_email_outbox.png` |
| Company dashboard/profile | PASS | `device_screenshots/54_company_dashboard_retest.png`, `55_company_profile.png` |
| Company GST Settings and save | PASS | `device_screenshots/56_company_gst.png`, `57_company_gst_saved.png` |
| Company AMC Contracts/search surface | PASS | `device_screenshots/58_company_amc.png` |
| Company Documents/search surface | PASS | `device_screenshots/60_company_documents.png`, `61_company_documents_search.png` |
| Company Payments | PASS | `device_screenshots/63_company_payment.png` |
| English language screen | PASS | `device_screenshots/64_company_language.png` |
| Hindi profile layout | PASS | `device_screenshots/65_company_hindi_profile.png` |
| Corporate dashboard/profile | PASS | `device_screenshots/68_corporate_dashboard.png`, `69_corporate_profile.png` |
| Corporate GST Settings | PASS | `device_screenshots/70_corporate_gst.png` |
| Corporate invoices/payments | NOT VERIFIED | NotificationShade reclaimed foreground during navigation |
| Corporate work reports/receipts/documents/settings | PASS for work reports/receipts/documents; settings previously PASS | Latest debug build exposed and verified the three new routes |
| Cross-role restart persistence | PARTIAL | Corporate session restoration verified; other roles remain unverified |

The latest foreground blocker is `NotificationShade` unexpectedly becoming the
current window while the device remains awake. No further automated taps were
attempted after that point to avoid interacting with unrelated phone UI.

## Latest Remaining-Workflow QA

| Area | Result | Evidence / finding |
| --- | --- | --- |
| Corporate invoice list | PASS | `device_screenshots/73_resume_corporate_state.png` |
| Corporate invoice detail | PASS | `device_screenshots/74_corporate_invoice_detail.png`; demo GST/tax fields and no-IRN notice visible |
| Corporate invoice search | PASS previously on shared invoices screen | Existing search surface rendered; no backend action claimed |
| Corporate invoice PDF/download | NOT VERIFIED | Detail screen exposes only `Acknowledge`; no PDF/download action is present |
| Corporate billing list | PASS | `device_screenshots/82_corporate_billing.png` |
| Corporate billing detail navigation | PASS | `device_screenshots/91_postfix_billing_detail.png`; local demo invoice detail dialog opens with invoice, amount, status and no-payment disclaimer |
| Corporate AMC list | PASS | `device_screenshots/78_corporate_amc_detail_list.png` |
| Corporate AMC dates/status/detail | PASS | `device_screenshots/79_corporate_amc_detail.png`, `80_corporate_amc_status_actions.png`; dates, milestones, status and demo notice visible |
| Corporate notification settings | PASS | `device_screenshots/85_corporate_notification_settings.png` |
| Corporate security settings | PASS | `device_screenshots/86_corporate_security_settings.png` |
| Corporate service history | PASS | `device_screenshots/103_corporate_service_history_empty_final.png`, `108_corporate_service_history_hindi.png`; English/Hindi empty state, navigation and back behavior verified |
| Corporate service history with data | PASS | `device_screenshots/127_corporate_service_history_persisted_hindi.png`, `133_corporate_history_after_restart_hindi.png`; submitted local demo request appears and survives relaunch |
| Corporate work reports/receipts/documents | PASS | New Corporate profile routes are reachable and verified in the latest debug build |
| Corporate create/edit/save workflows | NOT VERIFIED | No applicable controls were exposed on the tested corporate operations pages |
| Corporate restart persistence | PASS | `device_screenshots/128_restart_splash.png`, `129_restart_login.png`, `131_restart_corporate_home_hindi.png`, `133_corporate_history_after_restart_hindi.png`; language and submitted service request survived force-stop/relaunch |
| Customer/Technician/Company restart persistence | NOT VERIFIED | No physical saved-change/relaunch evidence was completed for these roles in this pass |

Post-fix application changes added local Corporate billing detail content, a
local Service History route with an explicit empty state, and distinct Corporate
Work Reports, Payment Receipts, and Documents routes. Corporate Service History
is physically verified in English and Hindi, with persistent demo data verified
across relaunch. The latest debug build also verified the new routes and PDF
previews on RMX3945. The current device log scan contained no Flutter exceptions
or `RenderFlex overflow` messages.

## Final Follow-up QA

| Area | Result | Evidence / finding |
| --- | --- | --- |
| Corporate Service History empty state | PASS | `device_screenshots/103_corporate_service_history_empty_final.png` |
| Corporate Service History Hindi | PASS | `device_screenshots/108_corporate_service_history_hindi.png` |
| Corporate Service History back navigation | PASS | `device_screenshots/109_corporate_profile_back_from_history.png` |
| Corporate service request creation | PASS | `device_screenshots/122_corporate_request_review_hindi.png`, `123_corporate_request_submitted_hindi.png` |
| Corporate history persistence after relaunch | PASS | `device_screenshots/133_corporate_history_after_restart_hindi.png` |
| Corporate AMC list/detail regression | PASS | `device_screenshots/110_corporate_amc_hindi.png`, `111_corporate_amc_detail_hindi.png`; detail uses raw demo-field presentation and remains largely English in Hindi mode |
| Corporate billing list/detail regression | PASS | `device_screenshots/114_corporate_billing_hindi.png`, `115_corporate_billing_detail_hindi.png`; dialog content remains largely English in Hindi mode |
| Corporate invoices list/detail regression | PASS | `device_screenshots/116_corporate_invoices_hindi.png`, `117_corporate_invoice_detail_hindi.png`; generic operations invoice detail opens with demo disclaimer |
| Corporate Work Reports | PASS | `device_screenshots/141_corporate_work_reports.png`, `142_corporate_work_reports_search.png`, `144_corporate_work_reports_confirmed_filter.png`, `145_corporate_work_report_detail.png` |
| Corporate Work Report PDF | PASS | `device_screenshots/146_corporate_work_report_pdf_preview.png`; demo/legal disclaimer visible |
| Corporate Receipts | PASS | `device_screenshots/149_corporate_payment_receipts.png`, `150_corporate_receipt_detail.png` |
| Corporate Documents | PASS | `device_screenshots/153_corporate_documents.png`, `154_corporate_document_detail.png` |
| Corporate Document PDF | PASS | `device_screenshots/155_corporate_document_pdf_preview.png`; demo/legal disclaimer visible |
| Corporate session restoration | PASS | `device_screenshots/156_corporate_session_restore.png`, `157_corporate_session_restore.png`; force-stop/relaunch returned directly to Corporate Home |
| Runtime error scan | PASS | Latest `adb logcat` scan contained no `FATAL EXCEPTION`, `FlutterError`, `E/flutter`, or `RenderFlex overflow` matches |

## Final Verification Pass

| Area | Result | Evidence |
| --- | --- | --- |
| Customer profile edit routing | PASS after fix | `device_screenshots/176_customer_profile_editor_fixed.png`; Edit Profile opens the editor instead of Addresses |
| Customer profile persistence | PASS | `device_screenshots/177_customer_profile_saved.png`, `178_customer_profile_after_restart.png`; address, city, saved address and notifications survived relaunch |
| Technician profile persistence | PASS | `device_screenshots/183_technician_editor_bottom.png`, `184_technician_profile_after_restart.png`; experience, saved address, portfolio and notification state survived relaunch |
| Company profile persistence | PASS | `device_screenshots/187_company_editor_bottom.png`, `188_company_profile_after_restart.png`; saved address, service area and notification state survived relaunch |
| Company workflow persistence | PASS | `device_screenshots/190_company_job_started.png`, `192_company_job_in_progress_after_restart.png`; job moved to In Progress and remained there after relaunch |
| Hindi AMC contract PDF | PASS | `device_screenshots/202_hindi_amc_pdf_preview.png`; embedded Devanagari font, dates, equipment table and demo banner rendered correctly |
| Hindi work report PDF | PASS | `device_screenshots/204_hindi_work_report_pdf_preview.png`; Unicode labels, work-order fields and demo disclaimer rendered correctly |
| Hindi GST invoice PDF | PASS | `device_screenshots/206_hindi_invoice_pdf_preview.png`; invoice fields, date, GST rows, totals and demo notice rendered correctly |
| Hindi payment receipt PDF | PASS | `device_screenshots/217_final_hindi_receipt_pdf_preview.png`; final APK rendered receipt fields, amount, date, Hindi status and demo disclaimer correctly |
| Final debug APK launch/install | PASS | `device_screenshots/215_final_debug_build_launch.png`, `216_final_debug_build_home.png` |
| Final runtime scan | PASS | Latest `adb logcat` scan contained no `FATAL EXCEPTION`, `FlutterError`, `E/flutter`, `Unhandled Exception`, or `RenderFlex overflow` matches |

## Git Repository Check

- The project directory is `/Users/tarundawande/Developer/Projects/Sabsudhrega_Frontend`.
- It contains no `.git` directory, and `git rev-parse --show-toplevel` fails with
  `fatal: not a git repository`.
- No Git metadata, remotes, configuration, or repository state was changed.

## Workforce Module Follow-up

| Area | Result | Evidence |
| --- | --- | --- |
| Workforce repository serialization and persistence | PASS | `test/workforce_repository_test.dart` |
| Company-to-technician assignment/report/approval workflow | PASS | `test/workforce_repository_test.dart` |
| Debug APK build and installation after workforce changes | PASS | `build/app/outputs/flutter-apk/app-debug.apk`, ADB install success |
| Android launch smoke check after workforce changes | PASS | RMX3945 launch via ADB; no fatal Flutter/runtime exception observed |
| Company workforce screens on device | PASS with follow-up limitations | See Workforce Physical QA Pass below |
| Technician workforce screens on device | PASS with follow-up limitations | See Workforce Physical QA Pass below |

## Workforce Physical QA Pass

| Workflow | Result | Evidence |
| --- | --- | --- |
| Company workforce overview, tabs, scrolling | PASS | `device_screenshots/220_company_workforce_overview_loaded.png`, `230_company_workforce_retest_team.png` |
| Team list, search/filter presentation, employee details and permissions | PASS | `device_screenshots/221_company_workforce_team.png`, `279_company_employee_detail_final.png` |
| Add employee form and persistence | PASS after fix | `device_screenshots/233_company_add_employee_form.png`, `234_company_employee_added_fixed.png`; moved from dialog to full-page form after red-screen assertion |
| Edit employee form and saved detail | PASS | `device_screenshots/280_company_employee_edit_form.png`, `281_company_employee_edited.png` |
| Attendance check-in and saved record count | PASS after fix | `device_screenshots/246_company_attendance_fixed.png`; local attendance records rendered after check-in |
| Company unassigned job detail and technician picker | PASS | `device_screenshots/237_company_unassigned_job_detail.png`, `238_company_assign_sheet.png`, `239_company_job_assigned.png` |
| Technician account sees the assigned BluePeak electrical job | PASS | `device_screenshots/256_technician_workforce_jobs.png` |
| Technician accept and start work | PASS | `device_screenshots/260_technician_job_after_relaunch.png`, `261_technician_job_started_after_relaunch.png` |
| Technician completion report form and submission | PASS after fix | `device_screenshots/265_final_report_form.png`, `266_final_report_submitted.png`; moved from dialog to full-page form after red-screen assertion |
| Report status persistence after force-stop/relaunch | PASS | `device_screenshots/267_final_report_after_relaunch.png` shows `Awaiting approval` |
| Company approval and status history | PASS | `device_screenshots/275_company_job_awaiting_approval.png`, `276_company_job_approved.png` |
| Employee workload/performance after approval | PASS | `device_screenshots/278_company_performance_after_approval.png`; Rahul shows 43 completed and 1 pending |
| English white/blue layout and compact scrolling | PASS | Screenshots `220` through `281`; no visible overflow in exercised screens |
| Hindi workforce labels/layout | NOT VERIFIED | Hindi was selected during the device session, but a dedicated workforce screenshot pass was not completed |
| Full rejection flow | NOT VERIFIED | Accept/start/report/approval were physically exercised; rejection was not separately completed |
| Final runtime log scan | PASS | Latest cleared-log scan contained no fatal Flutter/runtime exception after final build |
| Technician relogin after logout | PASS | RMX3945 returned to Demo Technician dashboard using seeded mobile `9090909091` and OTP `123456` |

## Workforce QA Continuation

| Workflow | Result | Evidence / finding |
| --- | --- | --- |
| Technician rejection reason and confirmation | PASS after fix | RMX3945 showed the reason dialog, accepted a non-empty reason, and returned to the assigned-jobs list with `Cancelled`; the first attempt exposed and fixed a dialog teardown assertion before the passing retest |
| Company-side rejected status | PASS | Company job detail showed `newRequest -> assigned:employee-rahul -> cancelled` and exposed `Reassign technician` |
| Rejection persistence after force-stop/relaunch | PASS | Technician relaunch returned to assigned workforce jobs with the rejected job still `Cancelled` |
| Reassignment workflow | PASS | Company picker reassigned the cancelled job to the newly added active employee; status history appended the new assignment |
| Company workforce English | PASS | RMX3945 overview, work orders, job detail, rejection and reassignment surfaces exercised |
| Company workforce Hindi | PASS after fix | Dedicated Hindi overview showed translated notice, metric labels, tabs, workflow heading and status labels without visible clipping |
| Technician workforce Hindi | PASS | Assigned workforce jobs screen showed Hindi title and translated cancelled status without visible overflow; fixture customer/job names remain demo data |
| Connected assignment/accept/start/report/approval path | PASS previously | Existing evidence `256` through `278` covers assignment, accept, start, report, approval and workload update |
| Explicit new progress-update button | NOT VERIFIED physically | Implemented and repository-tested, but the persisted device dataset was reassigned to a newly added employee who has no technician account; no false physical PASS claimed |
| Workforce persistence and workload counters | PASS | Rejection/reassignment repository test verifies persisted reason, status, and pending counters; prior approval evidence verifies completed/pending workload and performance |
| Final runtime scan after corrected build | PASS | Cleared RMX3945 log scan contained no `FATAL EXCEPTION`, `FlutterError`, `E/flutter`, `Unhandled Exception`, or `RenderFlex overflow` matches |

## Workforce Progress Continuation

| Workflow | Result | Evidence / finding |
| --- | --- | --- |
| Clean debug APK launch and seeded Technician login | PASS | RMX3945 was uninstalled/reinstalled with the latest debug APK; seeded Technician `9090909091` and OTP `123456` logged in successfully |
| Technician assigned job and start work | PASS | Fresh seeded `wf-job-1002` was assigned to Rahul, accepted, and moved to `Work started` |
| Technician Update Progress form | PASS | Progress form opened; non-empty progress details were entered and saved |
| Technician progress display | PASS | Job card showed `In progress` and the saved progress text |
| Company progress reflection | PASS | Company `wf-job-1002` detail showed the same progress update and `inProgress` status history |
| Progress persistence after force-stop/relaunch | PASS | Technician relaunch returned with `In progress` and the same saved progress text; Company later read the persisted record |
| Progress runtime scan | PASS | Cleared log scan after relaunch contained no `FATAL EXCEPTION`, `FlutterError`, `E/flutter`, `Unhandled Exception`, or `RenderFlex overflow` matches |

Note: Android input encoding displayed the entered demo text's `%s` separators literally in the saved note, but the value was non-empty, persisted, and rendered identically across Technician and Company. This is an ADB input limitation, not an application defect.

## Customer Home Hero Redesign Verification

Device: RMX3945, serial `TCLFDURWQONVDQYL`, latest debug APK.

| Area | Result | Evidence |
| --- | --- | --- |
| Original Customer Home layout outside hero | PASS | `device_screenshots/298_customer_hero_video_final_en.png`; metrics, original six-category grid, existing bottom navigation visible |
| Bundled video hero autoplay and automatic transition | PASS | Screenshot 298; runtime observation after 9 seconds changed hero greeting/content and video page |
| Video fallback assets and muted local playback | PASS | Screenshot 298; local bundled assets under `assets/videos/` and category-image fallbacks |
| Welcome message rotation | PASS | Device labels observed: `Welcome to SabSudhrega`, `Aapki seva, hamari zimmedari`, `Hello, Demo Customer` |
| Location selector and persisted address | PASS | `Baner, Pune` displayed in hero; selector remains inside hero |
| Hero search and suggestions | PASS | `device_screenshots/299_customer_hero_search_final_en.png`; `AC` query produced category/service suggestions |
| Hindi hero/layout | PASS | `device_screenshots/294_customer_original_layout_hero_hi.png`; Hindi greeting, location, metrics, category labels, and tabs rendered |
| Reduced-motion behavior | PASS | `test/customer_home_motion_test.dart`; timers disabled while static hero remains available |
| Technician, Company, Corporate dashboards | NOT MODIFIED | No dashboard files changed for this redesign |
| Runtime errors/compact overflow | PASS | `flutter analyze`, 211 Flutter tests, and compact Hindi test pass |

## Customer Home Hero Compactness Verification

| Area | Result | Evidence |
| --- | --- | --- |
| Hero reaches physical top edge behind status bar | PASS | `device_screenshots/300_customer_compact_edge_to_edge_hero.png`; status icons render over the video |
| Hero height reduced to responsive compact target | PASS | Screenshot 300; hero is approximately 30% of the usable device height versus the prior 430 logical-pixel layout |
| Top white strip removed | PASS | Screenshot 300; video begins at the physical display edge |
| Cover rendering and bottom-only clipping | PASS | Screenshot 300; video is center-cropped with no black bars and only bottom corners rounded |
| Embedded welcome, location, search, pagination | PASS | Screenshot 300 and device node inspection |
| Service Categories visible earlier | PASS | Screenshot 300; original categories begin immediately after the compact hero/marketplace content |
| Analyze, tests, APK build/install | PASS | `flutter analyze`; 211 tests; debug APK built and installed |
| Final runtime error scan | PASS | No `FATAL EXCEPTION`, `FlutterError`, `E/flutter`, `Unhandled Exception`, or `RenderFlex overflow` matches |

## Customer Home Professional Showcase Verification

| Area | Result | Evidence |
| --- | --- | --- |
| Approved hero unchanged | PASS | Existing edge-to-edge hero implementation retained; latest content screenshot begins below the hero |
| Compact service category grid | PASS | `device_screenshots/301_customer_professionals_after_categories.png`; six original categories remain and cards use compact balanced spacing |
| Top Professionals & Their Work placement | PASS | `device_screenshots/303_customer_professionals_final.png`; section follows the category grid |
| Horizontal 1.2-card professional slider | PASS | Screenshot 303 shows the next professional partially visible at the right edge |
| Professional profile details and demo labeling | PASS | Screenshot 303 shows name, category, experience, rating/reviews, service area, verified badge, and `Demo profile · Demo review data` |
| Portfolio image carousel | PASS | Screenshot 303 shows portfolio image and pagination dots; local category-specific assets are used per service type |
| View Work navigation | PASS | RMX3945 opened `Work Detail` for `AC Repair completed project` |
| View Profile navigation | PASS | RMX3945 opened `Professional Profile` for `Aarav Mehta 1` |
| Runtime/layout scan | PASS | Analyze clean, 211 tests pass, debug APK installed, and latest log scan has no Flutter or overflow errors |

Final local verification after this pass: `flutter analyze` reported no issues, all `210` Flutter tests passed, and `flutter build apk --debug` completed successfully.
