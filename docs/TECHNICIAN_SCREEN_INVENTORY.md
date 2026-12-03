# Individual Technician Screen Inventory

| Surface | Route/class | Current state |
|---|---|---|
| Login | `MobileLoginView`, `EmailLoginView` | Debug demo OTP; no production session |
| Registration | `IndividualTechnicianRegistrationScreen` | Six-step local wizard, draft and validation; no account/KYC submission |
| Dashboard Home | `_TechnicianHomeTab` | Greeting, online state, demo metrics, location/membership snapshot, lead/job counts, legacy activity and shortcuts |
| Leads | `TechnicianLeadsScreen` | Shared Customer requirement inbox; direct/open label, protected fields, accept/decline |
| Lead history | `TechnicianLeadHistoryScreen` | Accepted/rejected/expired provider events from shared local records |
| Jobs | `TechnicianJobsLifecycleScreen` | Accepted shared requirements, quote/work status and provider actions |
| Chat | `TechnicianChatInboxScreen`, `TechnicianJobChatScreen` | Accepted-job, consent-gated local threads over shared marketplace message events; delivery/moderation remain backend dependent |
| Profile | `TechnicianProfileScreen` | Profile menu and account settings |
| Services | `TechnicianServicesScreen` | Add/edit/delete, active/inactive state and public active-service projection |
| Locations | `TechnicianLocationsScreen` | Add/edit/delete, primary, radius and local serviceability preview; geocoding remains backend dependent |
| Portfolio | `TechnicianPortfolioScreen` | Add/edit/delete, media labels and before/after metadata; upload/moderation remain backend dependent |
| Workforce jobs | `TechnicianWorkforceJobsScreen` | Account-derived employee ID; shared company workflow remains local |
| Availability | `TechnicianAvailabilityScreen` | Account-scoped days and hours persistence |
| Membership | `TechnicianSubscriptionScreen` | Free/priority demo plan selection, dates, expiry/suspension display and local entitlement fixture |
| Financials | `TechnicianFinancialScreen`, `TechnicianExpensesScreen` | Job-derived summary plus account-scoped expense CRUD |
| Bank | `TechnicianBankSummaryScreen` | Masked demo account; no payout or verification |
| Reviews | `TechnicianReputationScreen` | Published Customer verified-review projection; provider response/moderation backend pending |
| Documents/KYC | `TechnicianDocumentsScreen` plus registration KYC | Typed pending/rejected/resubmission/verified local state and safe file labels; upload/verification incomplete |
| Operations | `OperationsHubScreen(role: 'technician')` | Local contracts/work orders/invoices/PDF previews |
| Notifications | `TechnicianNotificationsScreen` | Account-scoped preferences and local read marker; delivery sync incomplete |
| Support/privacy/legal | `TechnicianSupportScreen` plus shared security/legal routes | Local complaint drafts and honest deletion/backend boundaries |

The approved Customer Home hero and Company/Corporate surfaces were not changed.
