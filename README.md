# QA Engineer Take-Home Assessment — Algohire Technologies

**Candidate:** Abhishek Yewale  
**Role:** QA Engineer (Fresher, 0–1 Year)  
**Walkthrough Video (≤ 3 mins):** [Watch Live Walkthrough Video (Google Drive)](https://drive.google.com/file/d/1tZh94GyUoeZP-1-HQ1Z9GbvTel4Q50kh/view?usp=drive_link)

---

## Scope & Applications Under Test
- **Web Application (UI, UX, Functional, Exploratory):** [Shady Meadows B&B](https://automationintesting.online/) — Public booking portal and Admin panel.
- **API Testing:** [Restful-Booker API](https://restful-booker.herokuapp.com/) (15 requests with 7-step chained CRUD flow) and Shady Meadows B&B API (10 requests, including UI-vs-API comparison).
- **SQL Data Verification:** PostgreSQL booking dataset audited on `db-fiddle.com`.
- **Bonus Automation:** 3 Playwright + TypeScript smoke tests covering public rooms, contact form submission, and admin login via environment variables.

## Test Environment
- **OS & Browser:** Windows 11, Google Chrome (with DevTools)
- **Tools & Stack:** Postman, PostgreSQL (`db-fiddle.com`), Playwright, TypeScript, VS Code
- **Execution Dates:** December 5–6, 2026

---

## Deliverables Index

| # | Deliverable | Location |
| :--- | :--- | :--- |
| 1 | Consolidated Assessment Report (Parts 1, 2, 4, 6 & 7) | [`report/report.pdf`](report/report.pdf) |
| 2 | Test Case Suite (35 Test Cases + 8 Automation Picks) | [`test-cases/test-cases.csv`](test-cases/test-cases.csv) |
| 3 | Restful-Booker API Collection (15 Requests, Chained Flow) | [`api/restful-booker-collection.json`](api/restful-booker-collection.json) |
| 4 | Shady Meadows B&B API Collection (10 Requests) | [`api/collection.json`](api/collection.json) |
| 5 | SQL Queries, Data Audit & Findings (Part 5) | [`sql/queries.sql`](sql/queries.sql) |
| 6 | Execution Evidence (UI, API & SQL Screenshots) | [`evidence/`](evidence/) |
| 7 | Bonus UI Automation (Playwright + TypeScript + README) | [`automation/`](automation/) |
| 8 | Walkthrough Video (≤ 3 mins) | [Google Drive Link](https://drive.google.com/file/d/1tZh94GyUoeZP-1-HQ1Z9GbvTel4Q50kh/view?usp=drive_link) |

---

## Key Highlights
- **API Testing:** 31/31 assertions passed on Restful-Booker (including token/bookingId chaining, auth/security checks, and 4 documentation mismatches).
- **Critical Defects Caught:** Server-side double booking allowed via `POST /api/booking` (`201 Created` instead of `409 Conflict`), duplicate captured payment in SQL audit, inverted booking dates accepted by API/DB, and admin-to-public room sync failure.
- **Bonus Automation:** 3/3 Playwright smoke tests passing with credentials securely read from `.env` (excluded from Git).

---

## Note on AI Tools Used
I used AI tools (Gemini) to structure documentation templates, brainstorm edge cases, and speed up boilerplate Postman/Playwright scripting. Every test case, API request, SQL query, automation script, and bug report was executed and verified manually by me on the live environments, with all evidence captured directly from my own runs.