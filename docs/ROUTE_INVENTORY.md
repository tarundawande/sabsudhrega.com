# Dashboard Route Inventory

Audit scope: the four dashboard shells, their profile menus, visible inner-page
menus, dashboard cards, bottom navigation tabs, and the existing corporate,
technician, customer, and company inner screens.

## Primary Navigation

| Role | Home | Work / Requests | Jobs / History | Chat | Profile |
| --- | --- | --- | --- | --- | --- |
| Customer | `IndividualCustomerDashboard` | `CustomerExploreScreen` | `CustomerRequestsScreen` | `CustomerChatScreen` | `IndividualCustomerProfileScreen` |
| Technician | `IndividualTechnicianDashboard` | `TechnicianRequirementsScreen` | `TechnicianJobsScreen` | `CustomerChatScreen` | `TechnicianProfileScreen` |
| Company | `ServiceProviderCompanyDashboard` | `TechnicianRequirementsScreen` | `TechnicianJobsScreen` | `CustomerChatScreen` | `CompanyProfileScreen` |
| Corporate | `CorporateCustomerDashboard` | `CorporateTicketsScreen` | `CorporateServiceHistoryScreen` | `CustomerChatScreen` | `CorporateProfileScreen` |

## Distinct Business Destinations

| Visible option | Destination |
| --- | --- |
| GST / Registration Details | `GstSettingsScreen` |
| Invoices | `InvoicesScreen` |
| Payments / Billing | `PaymentsScreen` |
| Receipts | `ReceiptsScreen` |
| AMC Contracts | `AmcContractsScreen` |
| Work Reports | `WorkReportsScreen` |
| Documents / KYC | `DocumentsScreen` |
| Account Settings | `AccountSettingsScreen` |
| Employee Management | `EmployeeManagementScreen` |
| Roles & Permissions | `RolesPermissionsScreen` |
| Notification Preferences | `NotificationPreferencesScreen` |
| Security Settings | `SecuritySettingsScreen` |
| Bank Details | `BankDetailsScreen` |
| Record detail | `OperationsRecordDetailScreen` |
| Contract / Invoice / Report PDF | `OperationDocumentScreen` |

## Incorrect Patterns Found and Fixed

- Corporate invoices previously opened the generic operations hub; now opens `InvoicesScreen`.
- Customer invoice/payment option previously opened the generic operations hub; now opens `InvoicesScreen`.
- Company contract option previously opened the generic operations hub; now opens `AmcContractsScreen`.
- Company payment/billing option previously opened a static management list; now opens `PaymentsScreen`.
- Company business documents previously opened a static management list; now opens `DocumentsScreen`.
- Corporate employee, roles, notifications, and security options previously opened `BackendDependencyScreen`; each now has a distinct local settings destination.
- Technician documents previously opened the technician KYC screen regardless of document context; it now opens `DocumentsScreen`.
- Technician bank details and privacy/security previously opened `BackendDependencyScreen`; each now has a distinct local destination.
- Corporate registration details previously reused profile editing; it now opens `GstSettingsScreen`.
- Company registration details previously reused profile editing; it now opens `GstSettingsScreen`.

## Remaining Backend-Dependent Actions

- Account deletion confirmation still opens the backend dependency explanation because a real deletion must not be simulated.
- External email delivery, digital signatures, payment processing, GST verification, and real document storage remain intentionally local/demo-only.
