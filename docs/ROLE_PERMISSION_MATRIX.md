# Role Permission Matrix

`Own` means the user can operate records they own. `Tenant` means company or
corporate records within the active organization. `Admin` is an approved
operations role and is not implied by a frontend account type.

| Capability | Customer | Technician | Company | Corporate | Admin |
| --- | --- | --- | --- | --- | --- |
| Edit own profile/address | Own | Own | Own/Tenant | Own/Tenant | Support override, audited |
| Upload own documents | Own | Own | Own/Tenant | Own/Tenant | Review |
| Discover providers | Read | Read | Read | Read | Read |
| Save/contact provider | Own | Read | Own | Own | Support |
| Create service request | Own | No | Tenant | Tenant | Support |
| Accept/reject requirement | No | Own | Tenant | No | Override, audited |
| Manage jobs/status | Own request | Own assignment | Tenant assignments | Tenant oversight | Override, audited |
| Manage services/coverage | No | Own | Tenant | No | Moderate |
| Manage branches/equipment | No | No | Tenant branches | Tenant assets | Override, audited |
| Manage team/roles | No | No | Company admin | Corporate admin | Override, audited |
| AMC/enquiries/contracts | Read/request | Read assigned | Own proposals | Tenant owner | Approve/mediate |
| Quotations/invoices | Read own | Read assigned | Create company quotes | Read/dispute | Reconcile |
| Tickets | Create own | Assigned comments | Tenant operations | Tenant owner | Moderate |
| Chat | Own conversations | Assigned conversations | Company conversations | Tenant conversations | Moderation with audit |
| Notifications | Own | Own | Tenant recipients | Tenant recipients | Operations |
| KYC/verification decision | No | Submit own | Submit company | Submit company | Review/approve |
| Account deletion | Request | Request | Company admin request | Corporate admin request | Execute after policy |
