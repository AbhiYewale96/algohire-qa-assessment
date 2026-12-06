# Bonus Automation — Shady Meadows B&B (Playwright + TypeScript)

This folder contains 3 automated smoke tests for `https://automationintesting.online/` using Playwright and TypeScript.

## Automated Test Cases
1. **TC-01 (Homepage & Rooms):** Verifies the public homepage loads and room cards with "Book now" links are visible.
2. **TC-02 (Contact Form):** Submits the contact form with valid dummy data and asserts the confirmation message appears.
3. **TC-03 (Admin Login):** Logs into `/admin` using credentials loaded from environment variables and verifies the Logout button is visible.

## Setup & Execution
1. Install dependencies:
   ```bash
   cd automation
   npm install
   npx playwright install chromium