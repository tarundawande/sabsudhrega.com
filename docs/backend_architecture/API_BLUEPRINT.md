# API Blueprint

Base path: `/api/v1`

## Auth
- POST /auth/otp/send
- POST /auth/otp/verify
- POST /auth/social/google
- POST /auth/social/apple
- POST /auth/social/facebook
- POST /auth/refresh
- POST /auth/logout

## Accounts & Profiles
- GET /me
- PATCH /me
- POST /me/avatar
- DELETE /me

## Catalog
- GET /categories
- GET /categories/{id}
- GET /services

## Professional Discovery
- GET /professionals
- GET /professionals/{id}
- GET /professionals/{id}/portfolio
- GET /professionals/{id}/reviews

## Customer Requests
- POST /service-requests
- GET /service-requests
- GET /service-requests/{id}
- PATCH /service-requests/{id}/cancel

## Requirements
- POST /requirements
- GET /requirements
- GET /requirements/{id}
- POST /requirements/{id}/interest
- GET /requirements/{id}/interests

## Jobs
- GET /jobs
- GET /jobs/{id}
- PATCH /jobs/{id}/status

## Chat
- GET /conversations
- POST /conversations
- GET /conversations/{id}/messages
- POST /conversations/{id}/messages
- POST /conversations/{id}/read

## Portfolio
- POST /portfolio
- PATCH /portfolio/{id}
- DELETE /portfolio/{id}

## Favorites
- GET /favorites
- POST /favorites
- DELETE /favorites/{id}

## AMC / Corporate
- GET /contracts
- GET /contracts/{id}
- GET /equipment
- GET /equipment/{id}
- GET /tickets
- POST /tickets
- GET /tickets/{id}
- PATCH /tickets/{id}/status
- GET /invoices
- GET /invoices/{id}
- GET /providers
- GET /branches
- GET /invitations
- POST /invitations/{id}/accept
- POST /invitations/{id}/reject

## Notifications
- GET /notifications
- PATCH /notifications/{id}/read
- GET /notification-preferences
- PATCH /notification-preferences

## Complaints
- POST /complaints
- GET /complaints

## Admin
- GET /admin/users
- PATCH /admin/users/{id}
- GET /admin/kyc
- PATCH /admin/kyc/{id}
- GET /admin/reports
