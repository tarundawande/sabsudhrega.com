# Implementation Roadmap

## Phase 1: Auth & Accounts
- Objective: secure authentication and account creation.
- DB: users, identities, accounts, profiles.
- APIs: auth, me.
- Flutter: replace DemoAccountRepository.
- Security: OTP throttling, sessions.
- Testing: auth integration tests.
- Deploy: staging.

## Phase 2: Catalog & Profiles
- Objective: service catalogue and profile management.
- DB: categories, services, profiles.
- APIs: catalog, profile update.
- Flutter: replace PlaceholderServiceCatalogRepository.

## Phase 3: Discovery & Search
- Objective: professional discovery.
- DB: professional_services, locations.
- APIs: professionals search.
- Flutter: replace DemoCustomerDiscoveryRepository.

## Phase 4: Requests & Jobs
- Objective: service requests and job lifecycle.
- DB: service_requests, requirements, jobs.
- APIs: requests, requirements, jobs.
- Flutter: replace demo request repos.

## Phase 5: Chat
- Objective: real-time messaging.
- DB: conversations, messages.
- APIs: chat + WebSocket.
- Flutter: replace demo chat repo.

## Phase 6: Portfolio
- Objective: work showcase media.
- DB: portfolio_items.
- APIs: portfolio CRUD.
- Flutter: media upload.

## Phase 7: AMC & Corporate
- Objective: contracts, equipment, tickets.
- DB: amc, equipment, tickets, invoices.
- APIs: AMC module.
- Flutter: replace demo corporate repo.

## Phase 8: Billing & Payments
- Objective: invoices and payments.
- DB: invoices, payments, refunds.
- APIs: billing + webhooks.
- Flutter: payment UI.

## Phase 9: Notifications
- Objective: push/email/SMS.
- DB: notifications.
- APIs: notification service.

## Phase 10: Admin & Analytics
- Objective: admin panel and monitoring.
- DB: admin_users, audit_logs.
- APIs: admin endpoints.
