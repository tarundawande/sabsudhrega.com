# API Requirements

All endpoints require an API version prefix such as `/api/v1`. Responses should
use a common envelope with `data`, `meta`, and `requestId`; errors should use
`code`, `message`, `fieldErrors`, and `requestId`. Cursor pagination is required
for lists. Mutating requests accept an `Idempotency-Key`.

## Identity

- `POST /auth/otp/request`: mobile/email, purpose, rate-limit result.
- `POST /auth/otp/verify`: challenge, code, device metadata, tokens.
- `POST /auth/refresh`, `POST /auth/logout`, `GET /auth/sessions`.
- `GET /me`, `PATCH /me`, `POST /me/locale`.

## Profiles and files

- `GET/PATCH /profiles/{profileId}` with role-specific sections.
- `GET/POST/DELETE /profiles/{profileId}/addresses`.
- `GET/POST/DELETE /profiles/{profileId}/documents`.
- `POST /uploads/presign`, `POST /uploads/{id}/complete`.
- `POST /providers/{id}/verification-submissions`.

## Discovery and customer workflows

- `GET /catalog/categories`, `GET /providers` with query, location, service,
  availability, rating and sort filters.
- `GET /providers/{id}`, `GET /providers/{id}/work`.
- `GET/POST/DELETE /me/saved-providers`.
- `POST /service-requests`, `GET /service-requests`, `GET/PATCH
  /service-requests/{id}`, `POST /service-requests/{id}/cancel`.
- `POST /requirements`, `GET /requirements/{id}`.

## Provider/company operations

- `GET /provider/requirements`, `POST /provider/requirements/{id}/accept`,
  `POST /provider/requirements/{id}/reject`.
- `GET/POST/PATCH /provider/jobs`, `POST /jobs/{id}/status`.
- `GET/POST/PATCH/DELETE /provider/services`, `/provider/locations`, and
  `/provider/portfolio`.
- `GET/POST/PATCH /companies/{id}/branches`, `/employees`, `/assignments`.
- `GET/POST/PATCH /companies/{id}/quotations`.

## Corporate operations

- `GET/POST/PATCH /corporate/contracts`, `/renewals`.
- `GET/POST/PATCH /corporate/equipment`.
- `GET/POST/PATCH /corporate/branches`.
- `GET/POST/PATCH /corporate/tickets`, `/corporate/tickets/{id}/comments`.
- `GET /corporate/service-history` with provider, branch, equipment and date
  filters.
- `GET/POST /corporate/amc-enquiries` and `/corporate/service-requests`.
- `GET/POST/PATCH /corporate/invitations`.
- `GET /invoices`, `POST /invoices/{id}/disputes`, and payment-provider session
  endpoints. The server, not the client, confirms payment.

## Shared interactions

- `GET/PATCH /notifications`, `POST /notifications/{id}/read`.
- `GET/POST /conversations`, `GET/POST /conversations/{id}/messages`.
- WebSocket events for `message.created`, `message.read`, `job.updated`,
  `ticket.updated`, and `notification.created`.
- `POST /support/tickets`, `POST /reports`, `GET /legal/documents`.
