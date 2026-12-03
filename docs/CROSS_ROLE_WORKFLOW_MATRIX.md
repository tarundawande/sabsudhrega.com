# Cross-Role Workflow Matrix

| Workflow | Customer -> Technician | Customer -> Company | Corporate -> Technician | Corporate -> Company |
|---|---:|---:|---:|---:|
| Requirement validation and consent | Pass | Pass | Pass | Pass |
| Direct provider binding | Pass | Pass | Pass | Pass |
| Open paid-first dispatch | Pass | Pass | Pass | Pass |
| Free fallback after decline | Pass | Pass | Pass | Pass |
| Provider acceptance | Pass | Pass | Pass | Pass |
| Requirement-scoped contact | Pass | Pass | Pass | Pass |
| Company workforce materialization | N/A | Pass | N/A | Pass |
| Quote revision and expiry | Pass | Pass | Pass | Pass |
| Quote acceptance and booking | Pass | Pass | Pass | Pass |
| Slot, work report and completion | Pass | Pass | Pass | Pass |
| Invoice, payment and receipt | Pass | Pass | Pass | Pass |
| Verified immutable review | Pass | Pass | Pass | Pass |
| Buyer/account partition persistence | Pass | Pass | Pass | Pass |

Pass means locally automated and verified, not production-authorized or physically tested.

## Corporate-only controls

Corporate enterprise records retain organization, branch, role and approval metadata. The canonical marketplace submission is organization-owned. Existing legacy ticket, AMC and service-request repositories remain organization-scoped compatibility surfaces and are not alternate marketplace state machines.
