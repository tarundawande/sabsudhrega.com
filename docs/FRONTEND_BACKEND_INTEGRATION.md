# Frontend Backend Integration

## Repository seam

Keep the existing repository interfaces as the UI dependency. Introduce live
implementations beside each demo implementation and select them through an
injected `AppDataSource`/environment configuration. Do not let widgets import
HTTP clients or parse JSON.

Each repository should expose typed `Future`/`Stream` methods, cancellation,
retry-safe mutations and explicit domain failures. DTOs map API payloads into
the existing domain models. The current SharedPreferences repositories become
`Demo...Repository` implementations and remain useful for offline showcase and
widget tests.

## State and error contract

- Loading: skeleton or progress state.
- Empty: explanation plus next action.
- Offline/timeout: retry action and no false success.
- Validation: server field errors merged with local form validation.
- Unauthorized: clear session and route to login.
- Forbidden: role/tenant message without exposing data.
- Conflict: refresh and explain stale state.
- Mutation success: use server-returned entity and status, not a client-made ID.

## Upload and contact migration

Photos/documents use presigned uploads and report progress. Call, WhatsApp and
email buttons remain URL intents in the frontend, but live availability,
consent, audit and failure feedback come from provider/contact APIs. A URL
launch must distinguish `canLaunchUrl == false` from a successful external
action.

## Demo-to-live rollout

1. Add API client, auth token store and typed error mapper.
2. Implement read-only catalog/provider/profile adapters.
3. Replace customer discovery and request repositories behind the same UI.
4. Replace provider jobs/services/location repositories.
5. Replace company and corporate repositories, preserving local demo fixtures.
6. Add WebSocket notification/chat adapters and push registration.
7. Enable live mode only with environment configuration and integration tests.

No backend endpoint, production credential, database migration or production
authentication is implemented by this frontend task.
