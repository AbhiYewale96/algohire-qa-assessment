# QA Engineer Take-Home Assessment Report

- **Candidate:** Abhishek Yewale
- **Applications Under Test:** Shady Meadows B&B (`https://automationintesting.online/`) & Restful-Booker API (`https://restful-booker.herokuapp.com/`)
- **Environment:** Windows 11, Google Chrome, Postman Web/Desktop, PostgreSQL (`db-fiddle.com`)
- **Date:** December 5, 2026

---

## Part 1: Product Understanding — Product Brief

### Product Overview
Shady Meadows B&B (`automationintesting.online`) is a web-based bed-and-breakfast booking platform consisting of two main interfaces: a **public-facing website** where guests browse rooms, make reservations, and send inquiries, and a **protected admin panel** where the property owner manages room inventory, bookings, guest messages, and site branding.

### 1. Target Users & Goals
- **Prospective Guest (Leisure/Business Traveler):** Wants to view available room types, amenities, and pricing, select check-in/check-out dates, and complete a booking quickly without friction.
- **Guest with Accessibility or Special Needs:** Needs clear visibility into room accessibility features (e.g., wheelchair access) and a reliable way to contact the owner with specific requests before booking.
- **B&B Owner / Administrator:** Uses the admin area to add, edit, or remove rooms, view and manage guest bookings (via the calendar/report view), read and respond to guest messages, and update hotel branding details.
- **General Visitor / Pre-booking Inquirer:** Not ready to book immediately; wants to check location, contact details, and send general questions through the contact form.

### 2. Core User Flows
- **Browsing & Availability Search (Public):** Visitor lands on the homepage → uses the "Check Availability" date picker or scrolls to the Rooms section → reviews room images, descriptions, amenities (Wi-Fi, TV, Safe, etc.), and accessibility indicators.
- **Booking a Room (Public):** Guest clicks "Book now" → reviews selected check-in/check-out dates and price summary → enters personal details (First name, Last name, Email, Phone) → clicks "Reserve Now" → receives confirmation and sees the booked room hidden for those dates.
- **Contacting the Owner (Public):** Visitor scrolls to the "Send Us a Message" form → enters Name, Email, Phone, Subject, and Message → clicks Submit → receives confirmation that the inquiry was sent.
- **Managing Rooms, Bookings & Messages (Admin):** Owner navigates to `/admin` → logs in (`admin` / `password`) → manages Rooms (create/edit/delete), views bookings under Report, updates Branding, and reads/deletes inquiries under Messages.

### 3. Top 5 Business & Guest Risks (Ranked)
1. **Double Booking / Availability Sync Failure (Critical):** If two guests can book the same room for overlapping dates, or if booked dates do not immediately block availability, the B&B faces overbooking and reputational damage.
2. **Broken Booking Submission or Silent Failure (Critical):** If a guest submits a valid booking and the UI crashes or fails silently while failing to persist data, the business directly loses revenue and trust.
3. **Broken Admin Authentication / Unauthorized Access (High):** If unauthenticated users can access `/admin` endpoints or manipulate rooms/bookings via direct API calls, attackers could delete inventory, alter prices, or expose guest PII.
4. **UI, API, and Admin-to-Public Data Mismatch (High):** If room prices, availability, or details updated in the admin panel do not accurately reflect on the public site, guests will be misled on pricing and features.
5. **Contact Form / Message Loss (Medium):** If guest inquiries fail to reach the admin inbox or unread counters don't update, the owner misses pre-booking questions and potential conversions.

### 4. Assumptions & Questions for the Product Owner
**Assumptions:**
- The public practice environment resets data periodically; tests must create their own test data rather than relying on pre-existing records.
- No live payment gateway is integrated; bookings are confirmed without real financial transactions.
- The platform serves a single B&B property with a single admin role.

**Questions for the Product Owner:**
1. **Validation Rules:** What are the exact business rules for phone number formats (international vs. local), name lengths, and allowed special characters?
2. **Booking Policies:** Is same-day check-in/check-out (0 nights) permitted, and what is the maximum advance booking window?
3. **Cancellations & Modifications:** Can guests cancel or modify their own bookings, or must all changes go through the admin?
4. **Notifications:** Are automated email/SMS confirmations expected when a guest books a room or sends a message?
5. **Accessibility & Device Support:** Which WCAG level (e.g., AA) and mobile breakpoints are mandatory for release sign-off?

---

## Part 2: Exploratory Testing — Session Logs

### Session 1: Admin Panel, Room Management & Data Sync
- **Charter:** Explore the `/admin` area (Rooms, Messages) to test boundary validations, error handling, and admin-to-public data synchronization.
- **Heuristic Used:** Boundary Value Analysis & State-Based Thinking
- **Duration:** 45 minutes | **Environment:** Chrome (Windows 11), `https://automationintesting.online/admin`
- **What I Tried & Observed:**
  - **Room Price Boundaries:** Entered `0` (returned *"must be greater than or equal to 1"*) and `9999` (returned *"must be less than or equal to 999"*). Boundary validation works as expected.
  - **Duplicate Room Creation:** Attempted to create a room with an existing room number (`101`). Creation was blocked, but the UI displayed a generic *"Unexpected error occurred"* message instead of a clear duplicate-room warning.
  - **Empty Form Submission:** Clicked **Create** with all fields blank. Displayed a generic *"Failed to create room"* alert without highlighting which mandatory fields were missing.
  - **Admin Messages Unread Badge:** Opened the **Messages** tab (red badge `1`), read the unread message, and verified the badge cleared immediately.
  - **Admin-to-Public Sync:** Created a new room in `/admin/rooms` and navigated to the public Front Page. The newly created room appeared in the admin list but did not render under the public "Our Rooms" section even after a hard refresh.
- **Covered / Skipped:** Covered room creation, price boundaries, duplicate room numbers, message unread states, and public sync. Consciously skipped Branding edits and Report calendar drag-and-drop to stay time-boxed.
- **Bugs / Questions Raised:**
  1. **Admin-to-Public Room Sync Failure (High):** Newly created rooms in `/admin/rooms` do not appear on the public homepage.
  2. **Generic Error on Duplicate Room (Low/UX):** Displays *"Unexpected error occurred"* instead of *"Room number already exists"*.
  3. **Missing Field-Level Validation on Room Creation (Low/UX):** Submitting an empty form only shows *"Failed to create room"* without marking required fields.

### Session 2: Public Booking Flow, Double-Booking Check & Contact Form
- **Charter:** Explore the public room reservation flow, double-booking prevention, contact form, and browser console/network errors.
- **Heuristic Used:** SFDIPOT (Function, Data, Interfaces, Operations) & User Journey Tour
- **Duration:** 50 minutes | **Environment:** Chrome (Windows 11) + DevTools, `https://automationintesting.online/`
- **What I Tried & Observed:**
  - **Booking Phone Validation:** Entered valid guest details with a 10-digit phone number (`9122334455`). API returned `400 Bad Request` (`POST /api/booking`) and UI showed raw backend message *"size must be between 11 and 21"* without specifying the field name or providing a format hint.
  - **Valid Booking Confirmation:** Updated phone to 11 digits (`+918200776633`) and submitted; booking succeeded (`Booking Confirmed` for `2026-12-05` to `2026-12-06`).
  - **Double-Booking Prevention & Direct URL Edge Case:** On the homepage availability search for `05/12/2026 - 06/12/2026`, the booked Single Room was correctly hidden from "Our Rooms". However, navigating directly to the reservation URL (`/reservation/1?checkin=2026-12-05&checkout=2026-12-06`) and attempting to re-book crashed the page instead of showing a graceful "Room unavailable" message.
  - **UI Content & Asset Inspection:** Observed placeholder *Lorem Ipsum* text under **Room Description** on the live reservation page. DevTools Console also logged a `404 Not Found` error for `room1.jpg`.
  - **Contact Form End-to-End Flow:** Submitted the "Send Us a Message" form with a 10-digit phone number (triggered the same 11–21 character validation popup). Updated to 11 digits, submitted successfully, and verified the message appeared in `/admin` → **Messages**.
- **Covered / Skipped:** Covered end-to-end booking, direct URL conflict handling, contact form, and console/network inspection. Skipped mobile viewport and cross-browser testing for this session.
- **Bugs / Questions Raised:**
  1. **Page Crash on Direct URL Double-Booking Attempt (High):** Navigating directly to an already-booked room/date URL and submitting crashes the client page.
  2. **Unclear Validation Error & Missing Phone Format Hint (Medium/UX):** Raw error *"size must be between 11 and 21"* lacks field identification and input highlighting.
  3. **Placeholder Lorem Ipsum Text on Live Page (Low/UI):** Room Description displays dummy Latin text.
  4. **Missing Room Image Asset — 404 Console Error (Low/UI):** `room1.jpg` fails to load with HTTP `404`.

### Session 3: DevTools Network Inspection — UI vs. API Agreement
- **Charter:** Use Chrome DevTools Network tab to capture live requests made by the website (`GET /api/room`, `POST /api/booking`, `POST /api/auth/login`), compare UI display with API payloads, and replay/vary requests in Postman.
- **Heuristic Used:** Tour of Interfaces & Negative/Tampering Thinking
- **Duration:** 45 minutes | **Environment:** Chrome DevTools + Postman, `https://automationintesting.online/`
- **What I Tried & Observed:**
  - Captured `GET /api/room` and verified that the `"Lorem Ipsum"` text shown on the UI originates directly from the backend API response payload.
  - Captured `POST /api/auth/login` and verified authentication relies on a `Set-Cookie` token header rather than an `Authorization: Bearer` header.
  - Replayed `POST /api/booking` in Postman with overlapping dates for `roomid: 2`. While the public UI hides already-booked rooms in the availability picker, the backend API accepted the duplicate booking and returned `201 Created` instead of `409 Conflict`.
  - Verified that `POST /api/room` without a valid session cookie is properly blocked with `403 Forbidden`.
- **Covered / Skipped:** Covered auth cookie mechanics, room payload inspection, and booking conflict replay. Skipped rate-limiting and load testing per assessment rules.
- **Bugs / Questions Raised:**
  1. **API Accepts Double Bookings (`201` instead of `409`):** UI-level hiding is not backed by reliable server-side conflict enforcement.

---

## Part 4: API Testing — Written Findings

### 1. Test Suites Executed
- **Restful-Booker API (`api/restful-booker-collection.json`):** 15 requests covering health check, a **7-step chained CRUD flow** (Create Token → Create Booking → Get Booking → Full Update `PUT` → Partial Update `PATCH` → Delete → Verify `404`), invalid auth, security checks (missing/invalid token), and negative/edge cases. **Result: 31/31 assertions passed** (`evidence/api-03-restful-booker-run.png`).
- **Shady Meadows B&B API (`api/collection.json`):** 10 requests covering unauthorized room creation, admin login, room retrieval, booking validation, double-booking conflict, and contact messages. **Result: 13/14 assertions passed; 1 real defect caught** (`08 - Double Booking Conflict` returned `201` instead of `409`, `evidence/api-01-collection-run.png` & `evidence/api-02-double-booking-fail.png`).

### 2. Authentication Explanation (Restful-Booker)
- **How credentials are accepted:** `POST /auth` accepts JSON `{"username": "admin", "password": "password123"}` and returns a session token (`{"token": "..."}`). Protected endpoints (`PUT /booking/:id`, `PATCH /booking/:id`, `DELETE /booking/:id`) accept this token via the `Cookie: token=<value>` header (or Basic Auth `Authorization: Basic ...`).
- **Missing or invalid credentials:** Sending `PUT /booking/1` without a token (Request 12) or `DELETE /booking/1` with `Cookie: token=invalidtoken123` (Request 13) is rejected with `403 Forbidden`.
- **Wrong credentials on `/auth`:** Sending an invalid password to `POST /auth` (Request 09) does **not** return `401 Unauthorized`; it returns `200 OK` with `{"reason": "Bad credentials"}`.
- **Public endpoints:** `GET /booking`, `GET /booking/:id`, and `POST /booking` do not require authentication and ignore auth headers if supplied.

### 3. Documentation vs. Actual Behaviour Mismatches (Restful-Booker)
1. **Invalid Login Returns `200 OK` Instead of `401 Unauthorized`:**
   - *Request:* `POST /auth` with `{"username": "admin", "password": "wrongpass"}` (Request 09).
   - *Actual:* `200 OK` with `{"reason": "Bad credentials"}`. Standard REST and client expectations require `401 Unauthorized`.
2. **`DELETE /booking/:id` Returns `201 Created` Instead of `200 OK` or `204 No Content`:**
   - *Request:* `DELETE /booking/{{bookingId}}` with valid `Cookie: token={{token}}` (Request 07).
   - *Actual:* `201 Created` (body: `Created`). Although `GET` afterwards confirms `404 Not Found`, returning `201` on a delete operation violates HTTP semantics.
3. **Empty/Malformed Booking Body Returns `500 Internal Server Error` Instead of `400 Bad Request`:**
   - *Request:* `POST /booking` with body `{}` (Request 15).
   - *Actual:* `500 Internal Server Error` (`Internal Server Error`), indicating missing input validation before processing.
4. **Inverted Dates & Negative Price Accepted with `200 OK`:**
   - *Request:* `POST /booking` with `"totalprice": -500`, `"checkin": "2027-06-20"`, `"checkout": "2027-06-10"` (Request 14).
   - *Actual:* `200 OK` — booking is created with invalid business data.

### 4. Website vs. API Comparison (`automationintesting.online`)
- **Action:** Booked a room for specific dates in the browser UI, captured `POST /api/booking` via Chrome DevTools, and replayed an overlapping booking request for the same room and dates in Postman.
- **Finding:** The website UI hides the already-booked room in the availability picker to prevent double booking, whereas the API (`POST /api/booking`) accepted the conflicting request and returned `201 Created` instead of `409 Conflict` (`evidence/api-02-double-booking-fail.png`).

---

## Part 6: Bug Reports

### BUG-01: Double Booking Allowed on Overlapping Dates (API Business Logic Bug)
- **Type:** API / Non-Obvious (Website vs. API Disagreement — Part 4)
- **Severity:** Critical | **Priority:** P1 (Direct overbooking & revenue/trust risk)
- **Environment:** `POST https://automationintesting.online/api/booking`, Postman Runner, Dec 5, 2026
- **Steps to Reproduce:**
  1. Send `POST /api/booking` for `roomid: 2` with valid guest details and future `checkin`/`checkout` dates.
  2. Send a second `POST /api/booking` for the same `roomid: 2` with identical/overlapping dates.
- **Expected Result:** Server rejects the conflicting booking with `409 Conflict` (consistent with UI hiding booked rooms).
- **Actual Result:** API accepts the duplicate booking and returns `201 Created`.
- **Evidence:** `evidence/api-02-double-booking-fail.png`, `evidence/api-01-collection-run.png`

### BUG-02: Placeholder "Lorem Ipsum" Text Present in Room API & Live UI
- **Type:** UI / Content Defect (Part 2 & Part 4)
- **Severity:** Medium | **Priority:** P2 (Reduces user trust on live booking pages)
- **Environment:** `https://automationintesting.online/` & `GET /api/room`, Chrome on Windows 11
- **Steps to Reproduce:** Open a room reservation page or send `GET /api/room` and inspect the `description` field.
- **Expected Result:** Room descriptions should display real, domain-specific room details.
- **Actual Result:** Descriptions contain dummy `"Lorem Ipsum"` placeholder text.
- **Evidence:** Exploratory Session 2 & `GET /api/room` response inspection

### BUG-03: Duplicate Captured Payment Recorded for the Same Booking
- **Type:** Data Problem (Part 5 — SQL Audit)
- **Severity:** Critical | **Priority:** P0 (Direct financial impact — guest charged twice)
- **Environment:** PostgreSQL (`db-fiddle.com`), Assessment Dataset (`payments` table)
- **Steps to Reproduce:** Run `SELECT booking_id, amount, status, COUNT(*) FROM payments WHERE status = 'captured' GROUP BY booking_id, amount, status HAVING COUNT(*) > 1;`
- **Expected Result:** Each booking should have at most one captured charge for the same amount and timestamp, enforced via an idempotency key or unique constraint.
- **Actual Result:** `booking_id = 2` has two identical `captured` charges of `7500` (`payment id = 2` and `id = 3`) at `2026-02-03 11:31`.
- **Evidence:** Query & output in `sql/queries.sql`

### BUG-04: Booking Accepted with Check-out Date Earlier Than Check-in Date
- **Type:** Business Logic / Data & API Problem (Part 4 & Part 5)
- **Severity:** High | **Priority:** P1 (Corrupts availability and pricing calculations)
- **Environment:** PostgreSQL dataset (`bookings.id = 3`) & `POST https://restful-booker.herokuapp.com/booking`
- **Steps to Reproduce:**
  1. In SQL: `SELECT * FROM bookings WHERE checkout <= checkin;`
  2. In API: Send `POST /booking` with `"checkin": "2027-06-20"` and `"checkout": "2027-06-10"` (Request 14).
- **Expected Result:** Both database (`CHECK (checkout > checkin)`) and API (`400 Bad Request`) should reject inverted or zero-night date ranges.
- **Actual Result:** DB stores `id = 3` (`2026-03-05` to `2026-03-03`) and `id = 4` (same-day checkin/checkout); Restful-booker API returns `200 OK` and creates the invalid booking.
- **Evidence:** `sql/queries.sql` & Request 14 in `evidence/api-03-restful-booker-run.png`

### BUG-05: Invalid Login Credentials Return `200 OK` Instead of `401 Unauthorized`
- **Type:** API / Documentation & REST Standards Mismatch (Part 4)
- **Severity:** Medium | **Priority:** P2 (Breaks standard HTTP error handling for API clients)
- **Environment:** `POST https://restful-booker.herokuapp.com/auth`
- **Steps to Reproduce:** Send `POST /auth` with `{"username": "admin", "password": "wrongpass"}` (Request 09).
- **Expected Result:** API should return `401 Unauthorized` when credentials are invalid.
- **Actual Result:** API returns HTTP `200 OK` with body `{"reason": "Bad credentials"}`.
- **Evidence:** Request 09 in `evidence/api-03-restful-booker-run.png`

### BUG-06: Empty Booking Payload Triggers `500 Internal Server Error` Instead of `400 Bad Request`
- **Type:** API Validation / Error Handling Bug (Part 4)
- **Severity:** Medium | **Priority:** P2 (Unhandled server exception on malformed client input)
- **Environment:** `POST https://restful-booker.herokuapp.com/booking`
- **Steps to Reproduce:** Send `POST /booking` with an empty JSON body `{}` (Request 15).
- **Expected Result:** API should validate required fields and return `400 Bad Request` with field-level validation messages.
- **Actual Result:** API crashes with `500 Internal Server Error`.
- **Evidence:** Request 15 in `evidence/api-03-restful-booker-run.png`

### BUG-07: Admin-to-Public Room Sync Failure (Newly Created Room Not Visible on Public Site)
- **Type:** Integration / Non-Obvious (Admin & Public Site Interaction — Part 2)
- **Severity:** High | **Priority:** P1 (New inventory cannot be booked by guests)
- **Environment:** `https://automationintesting.online/admin` & public homepage, Chrome on Windows 11
- **Steps to Reproduce:**
  1. Log in to `/admin` and create a new valid room under Rooms.
  2. Navigate to the public Front Page and perform a hard refresh.
- **Expected Result:** Newly created room should appear under the public "Our Rooms" section.
- **Actual Result:** Room appears in `/admin/rooms` but does not render on the public homepage.
- **Evidence:** Exploratory Session 1 notes

### BUG-08: Raw Backend Validation Strings Exposed in UI Without Field Highlighting or Phone Format Hint
- **Type:** UX / Accessibility Gap (Part 2 & Part 4)
- **Severity:** Medium | **Priority:** P2 (Causes booking drop-offs and poor screen-reader usability)
- **Environment:** `https://automationintesting.online/` (Booking & Contact forms), Chrome on Windows 11
- **Steps to Reproduce:** Enter a standard 10-digit phone number (`9122334455`) or leave fields blank and submit.
- **Expected Result:** User-friendly messages should be linked to their respective input fields (`aria-describedby` / red border highlight), with upfront phone length hints.
- **Actual Result:** A generic red alert box dumps raw backend strings (e.g., `"size must be between 11 and 21"`) without highlighting which field failed.
- **Evidence:** Exploratory Session 2 & Request 07 in `evidence/api-01-collection-run.png`

---

## Part 7: Test Strategy and Improvements

### 1. Test Pyramid & Testing Split
To balance speed, reliability, and coverage for Shady Meadows B&B, testing should be split as follows:

- **Unit Tests (~50%):** Fast, isolated checks on business logic—date range overlap calculations, price-per-night totals, phone/email validation rules, and status transitions.
- **API / Integration Tests (~30%):** Automated Postman/Newman or Playwright API tests covering authentication (`Set-Cookie`/token), room CRUD permissions, booking creation/conflict handling (`409`), and contact message validation. This catches backend defects (like double booking) without brittle UI overhead.
- **UI End-to-End Tests (~10%):** Focused Playwright/Selenium flows for critical revenue paths only: browsing rooms, submitting a valid booking, admin login, and verifying admin room changes appear on the public site.
- **Manual Exploratory Testing (~10%):** Time-boxed charters focused on UX friction, accessibility, responsive layout, and UI-vs-API state mismatches.

### 2. Test Suites & Release Checklist

**Smoke Suite (Run on every build — ~5 mins)**
- Public homepage loads with room listings (`GET /api/room` returns `200`).
- Admin login succeeds with valid credentials (`POST /api/auth/login`).
- Single valid booking can be created (`POST /api/booking`).
- Contact form accepts a valid submission (`POST /api/message`).

**Regression Suite (Run before release)**
- All 15+ API tests (positive, negative, auth, and conflict cases).
- Core UI booking and admin room/message management flows.
- Validation checks (invalid phone lengths, empty payloads, past/inverted dates).
- Data integrity checks (no duplicate room numbers, no orphaned bookings/payments).

**Release Checklist**
- [ ] Smoke and regression suites pass with zero P0/P1 open defects.
- [ ] Double-booking prevention (`409 Conflict`) verified on API and UI.
- [ ] Unauthorized admin endpoints return `401`/`403`.
- [ ] No placeholder data (`Lorem Ipsum`) or console/5xx errors in staging.
- [ ] Environment variables and secrets are excluded from client bundles and repos.

### 3. Handling Resetting / Shared Test Data & Flaky Tests
- **Self-Contained Data Creation:** Never rely on pre-existing bookings or rooms. Each chained test flow creates its own test data (e.g., unique future date windows like `2027-06-10` to `2027-06-12` or dynamically generated dates) and cleans up via `DELETE` where supported.
- **Cookie & Session Isolation:** Run unauthorized security tests before login or with stored cookies disabled so cached sessions do not cause false failures.
- **Flakiness Control:** Use explicit API/DOM waits instead of fixed sleeps, isolate test state per run, and log full request/response payloads on failure for quick triage.

### 4. Top 3 Quality Measures to Track First
1. **Defect Escape Rate (Production vs. QA):** Measures how many bugs (especially booking/payment logic errors) reach users; directly reflects test effectiveness.
2. **API & Critical Flow Pass Rate:** Tracks stability of core booking and auth endpoints across builds.
3. **Mean Time to Detect (MTTD) & Flaky Test Rate:** Ensures automated suites stay trustworthy and fast enough to catch regressions early.

### 5. Top 5 Prioritised Improvements

| Priority | Problem | Proposed Change | Effort vs. Value |
| :--- | :--- | :--- | :--- |
| **1** | Overlapping bookings are accepted (`201` instead of `409`). | Enforce server-side date overlap checks and DB exclusion constraints on `(room_id, checkin, checkout)`. | Medium effort / **Very High value** |
| **2** | API accepts data that UI restricts or lacks strict validation (e.g., inverted dates, missing phone/email checks). | Centralise schema validation at the API layer and align frontend error messages with backend rules. | Medium effort / **High value** |
| **3** | Placeholder `"Lorem Ipsum"` text in room descriptions reduces trust. | Replace seed data with realistic copy and add a CI content/lint check for dummy strings. | Low effort / **Medium value** |
| **4** | Shared environment resets break hardcoded date tests. | Parameterise test dates dynamically in Postman/Playwright pre-request scripts. | Low effort / **High value** |
| **5** | Manual regression takes too long before releases. | Run the Postman collection via Newman + 3 core Playwright UI tests in GitHub Actions on every PR. | Medium effort / **High value** |