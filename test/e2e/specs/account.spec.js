// Account settings drawn by Thematiq (Pages::Account, #249): the profile, the Notifications card that summarises
// core's notification settings, and core's own page with ?classic=1.
const { test, expect } = require("@playwright/test");

test.describe("account settings", () => {
  test("Thematiq draws the page and the profile saves through core's form", async ({ page }) => {
    await page.goto("/my/account");
    const account = page.locator("[data-test-selector=thematiq-account]");
    await expect(account).toBeVisible();
    await expect(account.locator("#thematiq-account-form")).toHaveAttribute("action", /\/my\/account$/);
    await expect(account.locator('input[name="user[firstname]"]')).toHaveValue(/\S/);
  });

  // Scenario "Notifications summary": the card reads core's notification settings, and Change opens them.
  test("the Notifications card summarises core's settings and leads to them", async ({ page }) => {
    await page.goto("/my/account");
    const alerts = page.locator("[data-test-selector=thematiq-account-alerts] li");
    await expect(alerts).toHaveCount(5);
    await expect(alerts.filter({ hasText: "Mentions" })).toHaveCount(1);
    const card = page.locator("#thematiq-account-notifications");
    await expect(card.getByRole("link", { name: "Change" })).toHaveAttribute("href", /\/my\/notifications$/);
  });

  test("?classic=1 shows core's own page", async ({ page }) => {
    await page.goto("/my/account?classic=1");
    await expect(page.locator("[data-test-selector=thematiq-account]")).toHaveCount(0);
    await expect(page.locator("#content")).toBeVisible();
  });
});
