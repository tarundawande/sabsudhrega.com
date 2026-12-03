# Tech Stack Comparison

## Backend Framework
- Node.js (NestJS): fast ecosystem, good for realtime, TypeScript.
- Python (FastAPI): strong typing, good for data-heavy, slower ecosystem for mobile.
Recommendation: NestJS for unified TypeScript stack.

## Database
- PostgreSQL: relational, strong consistency, JSON support.
- MySQL: simpler but fewer advanced features.
Recommendation: PostgreSQL.

## Realtime
- Socket.IO / WebSocket gateway.
- Managed alternatives: Pusher/Ably.

## Storage
- AWS S3 / Cloudflare R2 / MinIO.

## OTP/SMS
- MSG91, Twilio, AWS SNS (India compliance).

## Email
- SendGrid, AWS SES, Postmark.

## Push
- FCM, APNs.

## Payments
- Razorpay, Cashfree, PayU (India-focused).

## Hosting
- Docker on VPS, AWS/GCP, or managed PaaS.

## Monitoring
- Sentry, Prometheus/Grafana, CloudWatch.
