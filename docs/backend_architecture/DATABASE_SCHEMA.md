# Database Schema

## Core Identity
- users (id PK, primary_mobile, primary_email, status, created_at, updated_at)
- user_identities (id PK, user_id FK, type, value, is_verified, is_primary)
- accounts (id PK, user_id FK, account_type, status, created_at)
- profiles (id PK, account_id FK, display_name, photo_url, bio, ...)

## Professional
- technician_profiles (account_id PK/FK, experience_years, skills, availability)
- service_provider_companies (account_id PK/FK, company_name, logo_url, verification_status)
- corporate_companies (account_id PK/FK, company_name, industry, size)
- company_branches (id PK, company_account_id FK, name, address, city, state, pincode, contact_person)

## Catalog
- service_categories (id PK, name, name_hi, parent_id nullable)
- service_subcategories (id PK, category_id FK, name, name_hi)

## Services & Coverage
- professional_services (id PK, account_id FK, category_id FK, subcategory_id FK, experience, description, active)
- service_locations (id PK, account_id FK, label, state, city, area, pincode, is_primary)
- coverage_areas (id PK, account_id FK, city, state, pincode)

## KYC
- kyc_records (id PK, account_id FK, type, document_url, status, reviewed_by, reviewed_at)

## Customer Requests
- service_requests (id PK, customer_account_id FK, professional_account_id FK nullable, service_id, status, description, location_id, preferred_date, created_at)
- request_attachments (id PK, request_id FK, media_url, type)
- request_timeline (id PK, request_id FK, status, note, created_at)

## Requirements / Jobs
- requirements (id PK, customer_account_id FK, category_id, subcategory_id, summary, location, urgency, status, created_at)
- requirement_interests (id PK, requirement_id FK, technician_account_id FK, status, created_at)
- jobs (id PK, request_id FK, customer_account_id FK, professional_account_id FK, status, schedule, created_at)
- job_timeline (id PK, job_id FK, status, note, created_at)

## Chat
- conversations (id PK, created_at, updated_at)
- conversation_participants (id PK, conversation_id FK, account_id FK, role, unread_count)
- messages (id PK, conversation_id FK, sender_account_id FK, type, content, media_url, created_at, read_at)

## Portfolio
- portfolio_items (id PK, account_id FK, title, category_id, description, media_url, before_media_url, after_media_url, likes_count, created_at)

## Favorites
- saved_professionals (id PK, customer_account_id FK, professional_account_id FK, created_at)

## AMC / Corporate
- amc_contracts (id PK, provider_account_id FK, client_account_id FK, contract_number, type, start_date, end_date, status)
- contract_equipment (id PK, contract_id FK, equipment_id FK)
- equipment (id PK, client_account_id FK, branch_id FK nullable, name, brand, model, asset_id, location, installation_date, coverage_status)
- maintenance_tickets (id PK, client_account_id FK, provider_account_id FK, equipment_id FK nullable, title, description, priority, status, created_at)
- service_visits (id PK, ticket_id FK, technician_account_id FK, visit_date, work_performed, status, notes)
- invoices (id PK, provider_account_id FK, client_account_id FK, ticket_id FK nullable, contract_id FK nullable, invoice_number, amount, currency, status, issued_at)
- payments (id PK, invoice_id FK, gateway_reference, amount, status, paid_at)
- refunds (id PK, payment_id FK, amount, status, reason, created_at)

## Notifications
- notifications (id PK, recipient_account_id FK, type, title, body, data_json, read_at, created_at)
- notification_preferences (id PK, account_id FK, channel, enabled)

## Reviews
- reviews (id PK, reviewer_account_id FK, professional_account_id FK, rating, comment, created_at)

## Complaints & Reports
- complaints (id PK, reporter_account_id FK, target_account_id FK nullable, type, subject, description, status, created_at)
- reports (id PK, reporter_account_id FK, target_account_id FK, reason, created_at)

## Invitations
- company_invitations (id PK, provider_account_id FK, client_account_id FK, status, created_at, responded_at)

## Admin & Audit
- admin_users (id PK, email, role, created_at)
- audit_logs (id PK, actor_account_id FK nullable, action, entity_type, entity_id, metadata_json, created_at)

## Indexes
- Index foreign keys.
- Unique constraints on mobile/email identities.
- Index status/date fields for filtering.
- Composite indexes for account_id + status.
