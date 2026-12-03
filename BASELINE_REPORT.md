# Sabsudhrega Frontend Baseline Report

## Backup
- Local backup: `/tmp/scratchpad/sabsudhrega_backup/Sabsudhrega_Frontend`
- Excluded: `build/`, `.dart_tool/`, `.idea/`

## Screens & Modules
- Splash, login/signup, OTP, account selection, registration flows (customer, technician, company, corporate).
- Individual Customer dashboard + Explore, Service Details, Professional Profile, Work Showcase, Request Service, My Requests, Request Details, Chat, Saved Professionals, Profile, Legal & Support.
- Individual Technician dashboard + requirements, jobs, services, locations, portfolio, profile.
- Service Provider Company dashboard + inner screens (reuse technician screens).
- Corporate Customer/AMC dashboard + contracts, equipment, tickets, billing, providers, branches, raise request, invitations.
- Shared: legal/support pages, empty states, theme, localization.

## Navigation
- Customer bottom nav: Home, Explore, Requests, Chat, Profile.
- Technician bottom nav: Dashboard, Requirements, Jobs, Chat, Profile.
- Company bottom nav: Dashboard, Requirements, Jobs, Chat, Profile.
- Corporate bottom nav: Dashboard, Contracts, Requests, Chat, Profile.

## Localization
- English and Hindi ARB files under `lib/l10n`.
- Global Inter typography with Noto Sans Devanagari fallback.

## Demo/Mock Data
- `lib/features/customer/data/*_repository.dart`
- `lib/features/technician/data/technician_repository.dart`
- `lib/features/corporate/data/corporate_repository.dart`
- `lib/features/auth/data/demo_account_repository.dart`

## Backend-Dependent Features
- OTP/auth, catalogue, requirements, requests, chat, portfolio media, AMC, equipment, tickets, billing, notifications, location data.

## Test Results
- `flutter analyze`: No issues found.
- Relevant tests: pass.
- Known failure: default `test/widget_test.dart` counter smoke test (unrelated boilerplate).

## Do Not Modify Casually
- `lib/features/auth` registration/OTP logic
- Demo accounts
- Splash animation
- Global theme tokens
- Localization architecture
