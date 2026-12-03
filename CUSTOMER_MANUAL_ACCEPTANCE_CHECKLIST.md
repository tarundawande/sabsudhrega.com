# Customer Manual Acceptance Checklist

Perform on a physical QA device after installing the debug APK. Mark only observed results.

- [ ] Fresh guest browse, login, registration, logout and account switch.
- [ ] English and Hindi Home layout, locked hero, status-bar treatment and required section order.
- [ ] Manual address, saved address, current-location permission denial and unsupported location fallback.
- [ ] Category, service, search, filter, sort, individual/company separation, save and restart persistence.
- [ ] Profile, project, portfolio, verified-review display and protected contact entry.
- [ ] Direct requirement and open requirement with Call, Message and Email consent choices.
- [ ] Paid-first offer, sequential decline/timeout, free fallback, retry, cancellation and duplicate prevention.
- [ ] Quote decline/request-again/accept, separate booking confirmation, slot change approval and work transitions.
- [ ] Completion acknowledgement, invoice, payment failure/retry/settlement and receipt document.
- [ ] Eligible review correction before submit, one submission, immutable read-only result and reminder stop.
- [ ] History, documents, job-scoped messaging, unread/read behavior and service notifications.
- [ ] Complaint, warranty, maintenance enquiry and rebooking with fresh consent.
- [ ] Saved professionals, addresses, language, notification/privacy settings, delete request and support/legal pages.
- [ ] Keyboard, scrolling, enlarged text, TalkBack labels, touch targets, rotation and reduced motion.
- [ ] Relaunch after each major transition and confirm account-specific records remain isolated.

Automated baseline: run `flutter analyze`, `flutter test`, and `flutter build apk --debug`. Do not mark physical behavior as verified from widget tests alone.
