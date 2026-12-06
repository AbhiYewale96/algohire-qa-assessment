import { test, expect } from '@playwright/test';
import * as dotenv from 'dotenv';

dotenv.config();

const BASE_URL = 'https://automationintesting.online';

test.describe('Shady Meadows B&B - Core Smoke Automation', () => {

  test('TC-01: Public homepage loads and displays available rooms', async ({ page }) => {
    await page.goto(BASE_URL);
    await expect(page).toHaveTitle(/Restful-booker-platform/i);
    const roomsHeading = page.getByRole('heading', { name: /Our Rooms/i });
    await expect(roomsHeading).toBeVisible();
    await expect(page.getByRole('link', { name: /Book now/i }).first()).toBeVisible();
  });

  test('TC-02: Contact form submits successfully with valid dummy data', async ({ page }) => {
    await page.goto(BASE_URL);
    await page.getByTestId('ContactName').fill('Rohan Patil');
    await page.getByTestId('ContactEmail').fill('rohan.patil@example.com');
    await page.getByTestId('ContactPhone').fill('09800000001');
    await page.getByTestId('ContactSubject').fill('Room Inquiry');
    await page.getByTestId('ContactDescription').fill('Checking availability for next weekend.');
    await page.getByRole('button', { name: /Submit/i }).click();

    await expect(page.getByText(/Thanks for getting in touch/i)).toBeVisible();
  });

  test('TC-03: Admin login succeeds using environment variables', async ({ page }) => {
    const username = process.env.ADMIN_USERNAME;
    const password = process.env.ADMIN_PASSWORD;
    expect(username, 'ADMIN_USERNAME env var must be set').toBeTruthy();
    expect(password, 'ADMIN_PASSWORD env var must be set').toBeTruthy();

    await page.goto(`${BASE_URL}/admin`);
    await page.getByPlaceholder('Enter username').fill(username!);
    await page.getByPlaceholder('Password').fill(password!);
    await page.getByRole('button', { name: /Login/i }).click();

    await expect(page.getByRole('button', { name: /Logout/i })).toBeVisible();
  });

});