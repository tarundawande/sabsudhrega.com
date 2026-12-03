# Company Existing System Audit

Audit date: 2026-12-02

## Scope

The Company entry point is `lib/features/company/presentation/company_dashboard.dart`. Before Phase 3 it was a thin wrapper around Technician requirements, jobs, services, locations, portfolio and generic chat screens. Workforce was the strongest reusable local workflow, but its persistence key ignored `companyId`.

## Findings And Fixes

| Area | Before Phase 3 | Current Phase 3 state |
| --- | --- | --- |
| Identity | Company account reached the dashboard, but shared records were not consistently tenant-scoped. | Workforce and Company workspace persistence use account-scoped keys and reject mismatched records. |
| Dashboard | Technician-shaped metrics and hardcoded team counts. | Workforce-backed team metrics, online state, activity, branches and Company workspace entry points. |
| CRM | No Company-owned lead/customer repository. | Local Company workspace contains leads, customers, consent summary and status transitions. |
| Workforce | Reusable assignments, attendance, reports, approval and reassignment. | Retained and company-scoped; Company Jobs route opens it with the active account. |
| Catalogue | Shared Technician editors. | Company workspace includes services, coverage, branches, portfolio and subscription eligibility records. |
| Finance | Generic operations destinations. | Company workspace includes quotes, invoices, expenses and local status progression; shared GST/PDF operations remain reusable. |
| AMC | Generic contracts destination. | Company workspace contains AMC contract and renewal records; existing AMC screen remains available. |
| Communication | Generic Customer chat route. | Retained as demo boundary; contact consent and job scope remain governed by canonical marketplace records. |

## Remaining Boundaries

- Shared preferences are local demo persistence, not authentication or server tenant authorization.
- Company workspace records are intentionally generic local records until backend resource contracts exist.
- Payment, GST filing, KYC review, document upload, push delivery and message transport are simulated or backend boundaries.
- Physical-device verification was not performed in this implementation pass.
