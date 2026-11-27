import { test, expect } from '@playwright/test';
import { evidencePath } from './helpers/evidence';
import { apiGet } from './helpers/api';

// Feature-independent on purpose: it stays valid whatever the home page shows.
test.describe('M0 — foundation', () => {
  // API calls go through the page's fetch so they use the same DNS mapping as the browser.
  test('AC-0.1 health endpoint answers Healthy through traefik', async ({ page }) => {
    await page.goto('/');
    const { status, body } = await apiGet(page, '/api/health');
    expect(status).toBe(200);
    expect(body).toBe('Healthy');
  });

  test('AC-0.2 home page shows the app title and API status', async ({ page }) => {
    // Wait for the page's data requests, so the evidence shows the finished page, not a spinner.
    await page.goto('/', { waitUntil: 'networkidle' });
    await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
    await expect(page.getByTestId('health-status')).toContainText('healthy');
    await page.screenshot({ path: evidencePath('M0', 'home'), fullPage: true });
  });
});
