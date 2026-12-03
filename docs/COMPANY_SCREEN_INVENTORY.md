# Company Screen Inventory

| Screen | Entry | Primary actions | State |
| --- | --- | --- | --- |
| Company home | Dashboard Home | Toggle online, view KPIs, branches, alerts and shortcuts | Local |
| CRM and leads | Work tab / home shortcut | Add lead, advance status, view consent summary | Local |
| Services and branches | Company workspace tab | View service, coverage, portfolio, branch and eligibility records | Local |
| Finance | Home shortcut / workspace | View quotes, invoices and expenses; advance record status | Local |
| AMC and maintenance | Profile and workspace | View contract and renewal context | Local |
| Company workforce | Home/profile | Employees, jobs, attendance, performance, reports and approvals | Local |
| Customer chat | Chat tab | Open existing demo conversation boundary | Local/backend boundary |
| Company profile | Profile tab | Edit profile, GST, documents, payments, language, security and logout | Local/backend boundary |
| Shared operations | Profile destinations | Contracts, invoices, reports, documents, payments and receipts | Local demo |

The Company screen shell uses direct `MaterialPageRoute` navigation consistent with the existing project. No production deep-link authorization is implied.
