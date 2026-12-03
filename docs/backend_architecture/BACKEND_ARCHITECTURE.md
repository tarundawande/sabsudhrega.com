# Sabsudhrega Backend Architecture

## Account Types
- Individual Customer
- Individual Technician
- Service Provider Company
- Corporate Customer / AMC Client

Each account has its own ownership, permissions, and profile data. Provider and corporate client accounts are never merged.

## Core Principles
- Backend is the source of truth for auth, data, and permissions.
- Frontend checks are UX only.
- All sensitive actions require server-side authorization.
- Demo repositories in Flutter will be replaced by API clients.

## Authentication & Security
- OTP for mobile/email.
- Social login (Google, Apple, Facebook).
- JWT access tokens + refresh tokens.
- Device/session management.
- Rate limiting and OTP throttling.
- Account recovery and secure linking.
- Account deletion workflow.

## Database
- Relational database (PostgreSQL recommended).
- Separate tables for identities, accounts, profiles, services, requests, contracts, tickets, billing, chat, notifications, audit logs.

## AMC / Corporate
- Provider invites corporate client.
- Client accepts/rejects invitation.
- Separate accounts and data ownership.
- Contracts, equipment, tickets, invoices linked by relationship IDs.

## Chat
- Real-time messaging via WebSocket.
- Conversations and messages stored in DB.
- Attachments in object storage.
- Push notifications for new messages.

## Payments & Billing
- Payment gateway webhooks.
- Idempotent transactions.
- Invoice and refund records.
- Reconciliation and settlement.

## Notifications
- Push, in-app, email, SMS/WhatsApp where compliant.
- Retry and delivery logs.

## Admin Panel
- KYC review, category management, complaints, analytics, audit logs.

## API
- REST API with versioning (/api/v1).
- Middleware for auth, roles, validation, rate limits.
- Pagination and standardized errors.

## Infrastructure
- Backend: Node.js/NestJS or Python/FastAPI.
- DB: PostgreSQL.
- Cache/queue: Redis.
- Storage: S3-compatible.
- Realtime: WebSocket gateway.
- Hosting: cloud VPS/container platform.
- Monitoring: Sentry + metrics.

## Frontend Integration
Existing demo repositories will be replaced:
- DemoAccountRepository -> Auth API
- PlaceholderServiceCatalogRepository -> Catalog API
- DemoCustomerDiscoveryRepository -> Professional discovery API
- DemoCustomerRequestRepository -> Request/ticket API
- DemoCustomerChatRepository -> Chat API
- DemoSavedProfessionalsRepository -> Favorites API
- Corporate/technician demo repos -> corresponding APIs

## Implementation Phases
1. Auth & user accounts
2. Catalog & profiles
3. Discovery & search
4. Requests/tickets
5. Chat
6. Portfolio/media
7. AMC & corporate
8. Billing/payments
9. Notifications
10. Admin & analytics
