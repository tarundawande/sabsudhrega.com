# Individual Technician Manual Acceptance Checklist

Perform only during the owner’s consolidated physical review. Automated tests do not count as physical verification.

- [ ] Demo technician login routes to the Technician dashboard; logout and restart restore the correct role.
- [ ] English and Hindi dashboard layouts remain compact, readable and consistent.
- [ ] Online/offline state persists for the current technician account and does not affect another account.
- [ ] Home shows location, membership, leads, jobs and financial/reputation summaries without claiming live data.
- [ ] Direct and open Customer requirements appear only for the correct provider.
- [ ] Paid-first, coverage, service, sequential offer, decline, expiry and free fallback behavior is correct.
- [ ] Lead history shows accepted, rejected, expired and cancelled outcomes.
- [ ] Customer phone, email and exact address remain hidden until the authorized grant and consent.
- [ ] Message-only, Call, Email and combined consent behave independently.
- [ ] Accepted lead becomes a job without implying quote acceptance or booking.
- [ ] Quote issue/revision, customer acceptance, booking confirmation and scheduling remain separate.
- [ ] Start work, progress, report and customer completion acknowledgement remain separate.
- [ ] Invoice, payment, receipt, payout and outstanding values are clearly distinguished as demo/local.
- [ ] Subscription free/priority demo state persists and does not alter organic public ranking.
- [ ] Services, locations, availability hours and portfolio changes persist to the correct account.
- [ ] Workforce jobs show only the current employee mapping, never another technician’s jobs.
- [ ] KYC review masks Aadhaar/PAN and no sensitive values appear in local draft storage.
- [ ] Verified Customer reviews display from completed job projections and cannot be edited/deleted by Technician.
- [ ] Notifications, privacy, support, deletion request and language settings show honest local/backend boundaries.
- [ ] Registration submission persists a local provider record; repeated submission does not duplicate it.
- [ ] KYC screen shows pending, simulated rejection, resubmission and verified states without raw document values.
- [ ] Quote dialog saves separate visit, labour and parts lines with an expiry and creates a new revision.
- [ ] Job Chat shows only accepted jobs with selected message consent; generic unrelated chats are not used for marketplace messages.
- [ ] Expenses, notification preferences/read state and support cases remain isolated to the signed-in Technician.
- [ ] Active services, primary coverage location, radius and before/after portfolio metadata are reflected in local profile surfaces.
- [ ] Keyboard, scrolling, enlarged text, TalkBack, rotation, reduced motion and error/empty/loading states are reviewed.

Automated final gate: `dart format`, `flutter analyze`, `flutter test`, `flutter build apk --debug`. Do not mark device results until actually observed.
