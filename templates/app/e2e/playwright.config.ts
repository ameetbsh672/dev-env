import { defineConfig, devices } from '@playwright/test';

const app = process.env.APP_NAME ?? 'app';
// Inside the playwright container, *.localhost must resolve to traefik, not to the container itself.
const traefikHost = process.env.DEVNET_TRAEFIK;

export default defineConfig({
  testDir: './tests',
  fullyParallel: false,
  workers: 1, // all specs share one app database, so they must not run concurrently
  retries: 0,
  reporter: [['list'], ['html', { open: 'never' }]],
  use: {
    baseURL: process.env.BASE_URL ?? `http://${app}.localhost`,
    screenshot: 'only-on-failure',
    trace: 'retain-on-failure',
    launchOptions: traefikHost
      ? { args: [`--host-resolver-rules=MAP *.localhost ${traefikHost}`] }
      : {},
  },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'] } }],
});
