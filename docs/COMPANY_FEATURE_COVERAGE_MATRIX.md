# Company Feature Coverage Matrix

Status: local-demo implementation review, 2026-12-02.

| Capability | Surface | Status | Evidence / limitation |
| --- | --- | --- | --- |
| Dashboard | Company home | IMPLEMENTED LOCAL | Workforce-backed KPIs, branches, alerts and shortcuts. |
| CRM leads | Company workspace CRM tab | IMPLEMENTED LOCAL | Seed records, add record, status progression and persistence. |
| Customer records | Company workspace CRM tab | IMPLEMENTED LOCAL | Company-scoped customer summaries; no unrestricted contact values. |
| Subscription eligibility | Services and branches tab | IMPLEMENTED LOCAL | Eligibility fixture and expiry explanation; no pricing or gateway. |
| Employees | Workforce tabs | IMPLEMENTED LOCAL | Add/edit/activate, workload, assignment, reports and attendance. |
| Roles and permissions | Workforce/repository | IMPLEMENTED LOCAL | Permission matrix tested for owner and technician boundaries. |
| Branches | Company workspace and profile | IMPLEMENTED LOCAL | Seeded branch records and branch context; full server CRUD deferred. |
| Dispatch | Workforce work orders | IMPLEMENTED LOCAL | Assignment, reassignment, status history and approval. |
| Attendance/performance | Workforce tabs | IMPLEMENTED LOCAL | Check-in and performance summaries persist locally. |
| Quotes | Company workspace finance/CRM records | IMPLEMENTED LOCAL | Version/status fixture; real quote calculation is not server-authoritative. |
| Invoices/GST/payments | Workspace plus shared operations | IMPLEMENTED LOCAL | GST/PDF/payment screens reusable; gateway and filing are not real. |
| Expenses | Company workspace finance | IMPLEMENTED LOCAL | Seed expense and status record; receipt upload is not durable. |
| AMC/preventive maintenance | AMC workspace and operations | IMPLEMENTED LOCAL | Contract/renewal records and workforce jobs; reminders are local. |
| Services/coverage/availability | Catalogue workspace and existing editors | IMPLEMENTED LOCAL | Service and coverage records; no live routing/capacity service. |
| Portfolio/reviews | Company portfolio screen and workspace menu | IMPLEMENTED LOCAL | Account-scoped project CRUD, draft/pending-review/published/rejected states, detail view, delete, submit-for-review, media before/after metadata and reviewer notes. Verified review authority remains canonical Customer completion; publication is illustrative locally. |
| Analytics/reports | Reports tab | IMPLEMENTED LOCAL | Seed report and local summary; export is demo-only. |
| Notifications/support/settings | Company profile, workspace menu and Company settings | IMPLEMENTED LOCAL | Account-scoped notification preferences, language navigation, support ticket creation/history/detail/status and attachment metadata. Push delivery, external support and server authorization remain backend boundaries. |
| Hindi and responsive layout | Shared theme and compact tests | IMPLEMENTED LOCAL | Analyzer and compact tests pass; manual accessibility review remains. |

No row in this matrix claims production readiness, server authorization or physical verification.
