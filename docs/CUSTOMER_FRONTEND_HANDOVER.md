# Customer frontend handover · 2 December 2026

Phase 5 cross-role verification confirms the Customer marketplace remains the canonical buyer-side lifecycle for Customer and Corporate buyers. The full cross-role suite covers both provider types through immutable review; Company acceptance also projects into the scoped workforce queue. Current local-demo verification is recorded in `CROSS_ROLE_INTEGRATION_AUDIT.md` and `PHASE_5_INTEGRATION_REPORT.md`.

This is the current inventory of reachable **Customer** workflows. The earlier audit and inventory are preserved as baseline evidence. The [marketplace contract](../SABSUDHREGA_MARKETPLACE_BUSINESS_RULES.md) remains authoritative for contact, matching and dispatch.

## Routes and behavior

Final customer audit verification: `flutter analyze` clean, full suite **266 passed**, and `flutter build apk --debug` successful. No screenshots or physical testing for this revision.

The final audit package is [CUSTOMER_FINAL_UI_UX_AUDIT.md](../CUSTOMER_FINAL_UI_UX_AUDIT.md), [CUSTOMER_FINAL_SCREEN_INVENTORY.md](../CUSTOMER_FINAL_SCREEN_INVENTORY.md), [CUSTOMER_BACKEND_API_REQUIREMENTS.md](../CUSTOMER_BACKEND_API_REQUIREMENTS.md), and [CUSTOMER_MANUAL_ACCEPTANCE_CHECKLIST.md](../CUSTOMER_MANUAL_ACCEPTANCE_CHECKLIST.md).

Home now presents categories, separate local technician/company rails, recent projects, then personal activity. Both View All routes retain provider type and selected location. Hero location selection accepts saved addresses, manual city/locality/PIN and an opt-in Android coarse location fix. Only the derived city label is retained for that fix. Permission denial, unavailable network location or a fix outside the demo centres leaves manual selection available. Physical permission and positioning behavior awaits device QA. Demo locality distances are estimates, not routing or live availability. Project cards link by provider and project ID to the same curated portfolio. Public cards use the immutable published review projection (zero reviews shows no average).

| Customer entry | Destination and responsibility |
|---|---|
| Splash / signup | Language, guest browsing, mobile/email demo OTP; known identities return to their role. A new individual buyer reviews registration, addresses and location; successful local registration enters the dashboard. Logout and login reuse the buyer ID. |
| Home / Explore | Approved video hero and location selector, catalog → subcategory → scoped results, bilingual search, filtering/sorting, saved professionals, exact individual/company profiles, service details, projects, gallery and sample public reviews. Below the hero the request row resumes an active requirement when available. |
| Profile → Addresses | Add, edit, choose primary and remove a saved address. The requirement form can select a saved address; the selected area remains visible and editable. |
| Profile contact section / My Requests → Post | Same requirement form. Direct submissions retain the selected ID; open submissions use the eligible, paid-first sequential queue. The response controls explicitly simulate the active professional. Contact and messaging permissions depend on the specific requirement and selected channels. |
| My Requests → `MarketTracking(id)` | Status, provider, next actions, quote revision and validity, visit/labour breakdown, review/decline, booking confirmation, slot proposal/approval, changes, work start, report, customer acknowledgement and cancellation. Previous `REQ-…` records remain labelled legacy demo; they cannot unlock contact or generate new invoices. |
| Completed service → billing | Completion creates an ordinary demo invoice for the accepted total. Pending/failed/settled payment attempts are separate commands. Only settlement creates a linked receipt. Invoice/receipt PDFs use local font assets and platform preview/share/print. No card details are collected. |
| Completed service → aftercare | One private job rating; optional 30-day repair warranty follow-up and demo outcome; eligible categories offer a maintenance enquiry and explicit acceptance of a two-visit, one-year sample plan. No automatic renewal. Repeat service opens a new editable form with fresh consent. |
| Chat tab / profile Chat / job conversation | `JobThread(requirementId)` rechecks the buyer's active matched message permission. Messages and simulated professional replies share that job and provider. Where several eligible jobs exist for one provider, choose the conversation. |
| Profile → Service history / Invoices & receipts / Notifications | Filtered views over the same buyer records. History includes completed and cancelled work; billing lists completed work. Service updates show the latest activity per requirement, open the exact job, and persist a read cursor. |
| Profile → preferences, help, legal, account | Profile editor, language, notification visibility, FAQ, About, legal policies, sign-out. A complaint in a job stores the customer's note and permits a clearly marked simulated response. The deletion control stores/withdraws a local request only. |

## Persisted model and transition boundaries

### Verified review extension (supersedes the private-feedback-only baseline below)

Home below the hero, My Requests, completed job details, history and service updates open `ServiceReviewScreen(jobId)`. Derive pending reminders from confirmed completion and absence of a review. The single `JobAction.review` event holds immutable stars, tags, note and up to three photo snapshots. `MarketplaceStore.submitReview` rechecks the current buyer, reloads the job and serializes eligibility check/write. Old private review events remain private and prevent resubmission. The final bilingual confirmation allows correction; the route becomes read-only once saved.

`MarketplaceStore.publishedFor(providerId)` derives a public allowlist from eligible version-2 records. Verified demo average/count/distribution exclude fictional seed examples. Suggested comments and an illustrative photo may publish immediately. Custom comments and gallery photos (up to 256 KiB each) stay owner-only pending moderation; there is no live moderator or external upload. The domain includes separate reply, abuse report and moderation decision contracts. Production needs indexed public projections rather than scanning local storage. See the [immutable review API and authorization contract](../SABSUDHREGA_MARKETPLACE_BUSINESS_RULES.md#verified-service-reviews).

`MarketplaceStore` implements `BookingRepository.list` and `perform(snapshot, action, …)`. Requirements retain the original `marketplace_demo_v1:<buyer>` key. Existing records deserialize without a read cursor. Every booking command reloads the buyer's record, checks the expected history length and allowed action, then persists the event and any phase change together. A stale snapshot cannot approve a replacement quote or settle twice. The UI derives available actions, documents, balance, aftercare and messaging from this record. `readCount` is not a business event. Local serialization is single-process only.

| From | Command / effect |
|---|---|
| Matched, awaiting quotation | Simulate incoming quote. Quote issue stores revision, expiry and integer paise lines. Decline or expiry allows another quote. Accepting an unexpired version records acceptance; a separate confirmation creates the booking. |
| Confirmed or scheduled | Propose future time → simulate approval. Rescheduling needs a fresh approval. No work start during a pending change. |
| Scheduled → working | Simulate work starting; record a work report. In-progress work goes through a complaint rather than immediate cancellation. |
| Working → completed | Customer acknowledges report. Amount due is the accepted quote total. No implied payment or rating. |
| Invoiced | Start payment → failed (retryable) or settled. Receipt ID links back to the invoice and requirement. Ordinary demo documents exclude parts and GST. |
| Completed | Review, eligible aftercare, complaint, messages and rebooking remain separate from settlement. |

## Production integration gates

Use authenticated server-assigned buyer/provider IDs and separate authorized projections. Replace debug OTP, preference-backed profile/session, simulated entitlement, device clock and single-process writes. See the marketplace contract for direct/open dispatch, timeout, eligibility, atomic assignment, abuse controls and redaction. Never upload the local preferences as an authorization source.

Implement versioned quote/revision endpoints, booking confirmation, availability/slot reservation and change approval, work reports and acknowledgement. Return permitted actions with resource version; require idempotency and optimistic concurrency on commands. Reconcile invoice lines, tax jurisdiction, currency and receipt references on the server. A payment intent and signed, deduplicated gateway webhook must determine settlement; support pending/unknown, failure, refund and reconciliation. Never map a simulation button to a production settlement command.

Messaging requires authenticated job participants, channel consent, block/revocation checks, durable IDs, moderation and delivery/read status. Distinguish saved locally from delivered. Use transactional outbox notifications, recipient preferences and authorized deep links. Secure media and document downloads by audience and expiry. Reviews require moderation before publication. Warranty/AMC entitlement, claim adjudication, actual visits, complaints, privacy export/deletion, retention and appeals need server-owned records and decisions.

## Known limitations and manual acceptance checklist

Verified review build: analysis clean; final audit regression tests and all **266 tests passed**. Debug APK: `build/app/outputs/flutter-apk/app-debug.apk`. Compact English/Hindi review tests exercise correction before confirmation and read-only state afterwards. No physical verification or screenshots for this build.

Demo contacts, quotes, coverage, availability, invoices and plan terms are fictional. Registration and data restoration are device-local; deleting app data removes them. Photo/video references are local picker paths; there is no durable upload. Opening the form again does not restore an unsubmitted draft. A local payment is not a bank transaction. Private feedback does not change public sample rating aggregates. There is no push delivery, background dispatch guarantee, external support case, real contract or live GPS. Legacy samples are not converted into booked jobs. No physical QA or owner visual approval was performed for this build.

1. Install in place on the QA phone. Test fresh and returning buyers, logout, guest guards, account switching, saved addresses/professionals, and restart without losing records.
2. In English and Hindi, search a specific service, compare both provider types, open work and reviews, then go back. Check hero video, status bar, keyboard, focus, reduced motion, TalkBack, enlarged text and rotation.
3. Exercise the direct, paid decline/timeout, free fallback, unmatched, retry and cancellation scenarios in the marketplace contract. Verify contact isolation and email-only versus message-only behavior across profile, chat and tracking.
4. Decline a quote, request another, accept it, confirm booking, propose/change a slot, approve, start work, record a report and acknowledge completion. Verify each intermediate state in My Requests after relaunch.
5. Open the invoice before payment. Simulate failure, retry and settle. Compare totals and document references on the receipt. Exercise PDF preview, platform share/print, file picker cancellation, permissions and low-storage errors.
6. Submit a private rating, warranty claim, AMC enquiry and complaint. Read a simulated response, open notifications and history, and rebook. Verify new consent is required and old invoices remain unchanged.
7. Disable service notifications, revisit the timeline, and test deletion-request cancellation/withdrawal. Check that no screen claims delivery, deletion, refund or payment outside the device.
