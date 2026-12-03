# Final Technology Stack Decision — Sabsudhrega

## 1. Recommended Stack
- Backend: NestJS (modular monolith)
- Database: PostgreSQL
- ORM: Prisma
- Auth: OTP + social login via managed identity + JWT
- Realtime: WebSocket (Socket.IO) gateway inside monolith
- Cache/Queue: Redis + BullMQ
- Storage: S3-compatible object storage
- Payments: Razorpay (India-first)
- Notifications: FCM + email + SMS
- Hosting: Docker on VPS or managed container platform

## 2. Alternatives Compared
- Backend: Express, FastAPI, Spring Boot, Laravel
- DB: MySQL, MongoDB
- ORM: TypeORM, Sequelize, Drizzle
- Realtime: Firebase, Pusher/Ably, polling
- Payments: Cashfree, PayU, Stripe

## 3. Reasons
- NestJS provides modular architecture, TypeScript, guards, and easy scaling.
- PostgreSQL offers strong consistency and relational integrity.
- Prisma provides type-safe DB access and migrations.
- Modular monolith avoids microservice complexity early.

## 4. System Architecture
- Single backend service with modules: auth, users, catalog, discovery, requests, jobs, chat, portfolio, corporate, billing, notifications, admin.
- PostgreSQL as primary data store.
- Redis for cache/sessions/queues.
- Object storage for media/KYC.

## 5. Development Environment
- Docker Compose for API + Postgres + Redis.
- Prisma migrations.
- Environment-based config.

## 6. Production Architecture
- Load-balanced API instances.
- Managed Postgres.
- Redis cluster.
- CDN for static/media.
- Background workers for notifications/emails.

## 7. Security Architecture
- JWT + refresh tokens.
- RBAC middleware.
- OTP throttling.
- Encrypted KYC storage.
- Audit logs.
- Rate limiting.

## 8. Database Strategy
- PostgreSQL with Prisma migrations.
- Strong constraints and foreign keys.
- Indexes on status/date/account.

## 9. Authentication Strategy
- OTP for mobile/email.
- Social login via verified providers.
- Account linking with single identity policy.
- Session/device management.

## 10. API Strategy
- REST v1.
- Validation DTOs.
- Standard error format.
- Pagination.
- Rate limits.

## 11. Chat Strategy
- WebSocket gateway in monolith.
- Persist messages in Postgres.
- Attachments in object storage.
- Push notifications.

## 12. Payment Strategy
- Razorpay for India.
- Webhook verification.
- Idempotent transactions.
- Invoice/refund records.

## 13. File Storage Strategy
- S3-compatible storage.
- Signed URLs.
- Separate buckets for KYC/portfolio.

## 14. Notification Strategy
- FCM push.
- Email via SES/SendGrid.
- SMS via MSG91/Twilio.
- Retry queue.

## 15. Hosting Strategy
- Start with VPS/container platform.
- Move to managed services as scale grows.

## 16. Cost Strategy
- Low-cost VPS initially.
- Managed DB when revenue supports.
- Avoid expensive managed services early.

## 17. Future Scaling
- Split modules into services only if needed.
- Add read replicas.
- CDN and caching.

## 18. Risks & Tradeoffs
- Modular monolith may need refactor later.
- Vendor lock-in for payments/SMS.
- Realtime scaling requires Redis adapter.

## 19. Final Approved Stack Summary
- NestJS + PostgreSQL + Prisma + Redis + S3 + Razorpay + FCM.

## 20. Implementation Sequence
1. Auth & accounts
2. Catalog & profiles
3. Discovery
4. Requests/jobs
5. Chat
6. Portfolio
7. AMC/corporate
8. Billing/payments
9. Notifications
10. Admin
