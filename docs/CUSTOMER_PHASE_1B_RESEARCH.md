# Customer Phase 1B — professional identity and work evidence

## Scope and carry-forward

Customer profiles, public services, work portfolios and read-only sample reviews only. Phase 1A visual approval is still pending. Its approved hero and discovery/search/filter interaction are protected; the native MediaCodec dead-thread warning remains an open platform investigation. No production identity, messaging, quotation, booking or payment backend is implied by this phase.

## Research ledger (public material consulted before implementation)

These are observations of public first-party pages/publisher descriptions, not claims of hands-on signed-in competitor testing. Recommendations in the last column are specific to SabSudhrega.

| Source | Observed finding | Product decision |
|---|---|---|
| [Urban Company Pune](https://www.urbancompany.com/pune) | Task offerings pair starting prices and duration; separate trust and warranty explanations. | Label price basis, visit fees, exclusions and illustrative warranty at service level; no universal instant-book CTA. |
| [Airbnb — ratings for homes](https://www.airbnb.com/help/article/1257) | Overall rating is distinct from category ratings; counts and review ordering have explicit meaning. | Calculate profile mean, histogram and count from the same selected-provider review records; filtering must not change the overall aggregate. |
| [Thumbtack publisher description](https://itunes.apple.com/lookup?id=852703300&country=us) | Cost estimates, business details, photos/reviews and messaging support comparison before hiring. The website yielded no readable body. | Expose scope/price before requesting; retain provider and service IDs into the existing entry. Never route Contact to an unrelated inbox. |
| [Houzz publisher description](https://itunes.apple.com/lookup?id=399563465&country=us) | Past-work photos, high-resolution project imagery, reviews, saving and sharing support professional selection. Direct web pages were blocked by a client challenge/404. | Featured projects → full gallery → own project detail → full-screen photo; retain owner IDs and captions. Before/after only when a legitimate pair is supplied. |
| [Taskrabbit — how it works](https://www.taskrabbit.com/how-it-works) | Compare skills/rates/reviews, choose a person, clarify task details, then book. | Put identity, trade, coverage and evidence ahead of conversion; distinguish a quote enquiry from a confirmed booking. |
| [LinkedIn — create a good profile](https://www.linkedin.com/help/linkedin/answer/a554351) | Professional portrait, descriptive headline, concise About, skills/experience and media samples convey identity. | Compact portrait-led individual header, meaningful public expertise and qualification metadata, instead of a tall centered generic card. |
| [Google Business Profile guidelines](https://support.google.com/business/answer/3038177?hl=en) | Accurate business name, service area, hours and category; descriptions explain distinct services; private/confidential information is prohibited. | Differentiate company brand/cover, team capacity and branches from a person's qualifications; use an explicit public-data allowlist, never employee/KYC/bank records. |

Some initially requested URLs returned unrelated legal content or 404s; those pages were discarded, not treated as evidence. No competitor branding or visual assets are copied.

## Existing application audit

* `TechnicianProfileScreen` is the shared Customer-facing person/company constructor. It correctly rejects unknown IDs after 1A, but resolves only the discovery slice. Its centered identity/save/quote stack repeats information, uses a single generic About and a hardcoded 4.8 review unrelated to the selected person.
* `DemoCustomerDiscoveryRepository` exposes 24 technicians/10 companies and six work items from `DemoDataStore`. Profiles and work now have stable provider IDs. However rating/count fields are generated independently of the underlying review rows; portfolio fields have one photo and no project detail metadata.
* Central services/work/reviews contain IDs, owner IDs, category IDs, indicative amount/duration and dates. Some generated service/work associations have different trades or owners when cycles wrap; only valid owned associations may be reused. Do not attach unrelated work or silently substitute a profile to fill a page.
* `WorkDetailScreen` is a one-photo read-only panel. Home's View Work and profile thumbnails use it. Retain its legacy constructor while delegating to ID-resolved Customer detail. There is no complete gallery, full-screen viewer, distribution, sort/filter or service-detail route.
* `SaveProvider` and `DemoSavedProfessionalsRepository` already persist selected IDs. Reuse their keys and seed-preserving behavior; no demo reset. Discovery/detail return state is already tested and must remain intact.
* `RequestServiceScreen` accepts names/address but not stable provider/service IDs or enquiry intent, and hardcodes individual type. Add only backward-compatible optional context, preserving the existing request entry/lifecycle. Its attachment/date and cancellation issues remain later-phase findings.
* Existing chat threads belong to different fixture people and have no provider-ID resolution. A named backend-dependent chat explanation is preferable to opening an unrelated thread or pretending a message was delivered.

## Implementation direction

1. Add a typed **public profile aggregate** repository: identity, services, owned projects, reviews and public business/person facts. Derive it deterministically from existing IDs without rewriting stored data or other-role repositories.
2. Person: portrait/name/trade, sample rating/count, experience/work total, coverage and availability explanation; concise About/skills/languages/qualifications. Company: distinct monogram/logo, cover, business tenure/team/branches/capabilities, sample public credentials and truthful GST status.
3. One unobtrusive demo disclosure; explain verification, public credentials and sample warranty on demand. Public documents are limited to fictional public titles/issuer/year, never private files, numbers or staff contacts.
4. Services have distinct fixed/starting/inspection/quote price bases, scope, duration, inclusion/exclusion, fee and AMC/warranty terms. Portfolio projects have their own IDs and service links. Stock images are illustrative, never genuine before/after claims.
5. Review aggregate and distribution share one source. Sort/filter changes the visible list only; optional sample responses/photos remain visibly fictional. Empty lists remain honest.
6. Compact sticky conversion controls, task-relevant service/project CTAs, exact ownership guards and explicit unavailable states. Share copies a clearly labeled local reference; report saves an explicitly local draft unless production services are supplied.

## Initial acceptance evidence

Capture technician and company entry and work detail before changes on the current debug APK where possible; record matching English/Hindi widget baselines. Later tests must cover wrong ID/ownership, missing records, empty/retry/image failure, review arithmetic/sorting, both provider types, navigation context, guest gates and persistence. Physical PASS requires actual device interaction/screenshots, not a green widget suite. No claim of world-class quality is made before visual approval.
