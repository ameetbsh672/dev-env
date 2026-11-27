import { test, expect } from '@playwright/test';
import { evidencePath } from './helpers/evidence';
import { apiGet } from './helpers/api';

test.describe('M0 — foundation', () => {
  test('AC-0.1 health endpoint returns 200 through traefik', async ({ page }) => {
    await page.goto('/');
    const { status, body } = await apiGet(page, '/api/health');
    expect(status).toBe(200);
    expect(body).toBe('Healthy');
  });

  test('AC-0.2 home page shows the app title and API status', async ({ page }) => {
    await page.goto('/');
    await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
    await expect(page.getByTestId('health-status')).toContainText('healthy');
    // Wait for the data to load, so the evidence shows the finished page, not a spinner.
    await expect(page.getByTestId('greeting-list')).toBeVisible();
    await page.screenshot({ path: evidencePath('M0', 'home'), fullPage: true });
  });
});
