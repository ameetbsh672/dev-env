import type { Page } from '@playwright/test';

/**
 * Calls the API from inside the page, so it uses the same DNS mapping as the browser.
 * (The `request` fixture resolves *.localhost via Node inside the container and fails.)
 */
export async function apiGet<T = unknown>(page: Page, path: string): Promise<{ status: number; body: T }> {
  return page.evaluate(async (p) => {
    const res = await fetch(p);
    const text = await res.text();
    let body: unknown = text;
    try { body = JSON.parse(text); } catch { /* not JSON */ }
    return { status: res.status, body };
  }, path) as Promise<{ status: number; body: T }>;
}
