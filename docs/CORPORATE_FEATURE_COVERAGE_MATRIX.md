# Corporate Feature Coverage Matrix

| Capability | Status | Evidence / limitation |
| --- | --- | --- |
| Organization profile and registration | PARTIAL | Existing registration/profile routes; verification is local-demo. |
| Enterprise dashboard | IMPLEMENTED LOCAL | Derived branch, asset, request, approval, maintenance, AMC and finance metrics. |
| Branch/facility management | IMPLEMENTED LOCAL | Scoped branch records, filtering and archive/reactivate action. |
| Asset register | IMPLEMENTED LOCAL | Asset identity, location, warranty/coverage, history context and archive action. |
| Service requests | IMPLEMENTED LOCAL | Branch/asset request creation and canonical MarketplaceStore submission. |
| Contact/dispatch rules | IMPLEMENTED LOCAL ADAPTER | In-app consent and canonical provider ranking; production authorization remains server-side. |
| Approval workflow | IMPLEMENTED LOCAL | Role-aware approval and history; thresholds are demo fixtures. |
| Quote/booking/work lifecycle | IMPLEMENTED LOCAL MODEL | Separate statuses are represented; provider-side synchronization remains local/backend boundary. |
| Preventive maintenance | IMPLEMENTED LOCAL | Recurrence/checklist context, upcoming state and completion transition. |
| AMC/contracts | IMPLEMENTED LOCAL | Contracts, covered branches/assets context and renewal detail; commercial terms are non-binding. |
| Vendors | IMPLEMENTED LOCAL | Individual and Company vendor records; contact remains job-scoped. |
| Corporate team/permissions | IMPLEMENTED LOCAL | Organization roles, invitation context and permission matrix. |
| Finance/procurement | IMPLEMENTED LOCAL | Invoices, expenses, purchase orders, amounts and status; no real payment. |
| Verified reviews | IMPLEMENTED LOCAL | Completed service prerequisite and duplicate prevention. |
| Reports/analytics | IMPLEMENTED LOCAL | Derived local summaries and report records; no fabricated live metrics. |
| Communication/settings | IMPLEMENTED LOCAL | Organization/job-scoped conversation history, local outbox pending/failed/retry states, shared notification categories/read-all/read state and scoped preferences. Push, contact exchange and external delivery remain backend work. |
| English/Hindi compact layout | IMPLEMENTED LOCAL | Corporate dashboard and existing Corporate screen compact coverage passes. |

No status above claims production readiness or physical-device verification.
