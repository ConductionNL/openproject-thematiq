// Launchpad as the start page: the logo and the app switcher lead to Launchpad, and only with a Nextcloud address.
const { test, expect } = require("@playwright/test");

const NEXTCLOUD = "https://cloud.example.org";
let before;

async function save(page, address, on) {
  await page.goto("/admin/thematiq");
  const was = { address: await page.locator("#thematiq-nextcloud-url").inputValue(), on: await page.locator("#thematiq-launchpad-start").isChecked() };
  await page.locator("#thematiq-nextcloud-url").fill(address);
  await page.locator("#thematiq-launchpad-start").setChecked(on);
  await Promise.all([page.waitForEvent("framenavigated"), page.locator("#thematiq-shell-form").getByRole("button", { name: "Save", exact: true }).click()]);
  return was;
}

test.describe.serial("Launchpad as the start page", () => {
  test.beforeAll(async ({ browser }) => { const page = await browser.newPage(); before = await save(page, NEXTCLOUD, true); await page.close(); });
  test.afterAll(async ({ browser }) => { const page = await browser.newPage(); await save(page, before.address, before.on); await page.close(); });

  test("the logo leads to Launchpad, and the app switcher holds its apps with Projects among them", async ({ page }) => {
    await page.goto("/work_packages");
    await expect(page.locator("[data-test-selector=thematiq-brand]")).toHaveAttribute("href", `${NEXTCLOUD}/apps/launchpad/`);
    await page.getByRole("button", { name: "All apps and modules" }).click();
    const names = page.locator("#thematiq-switcher .thematiq-apps--name");
    await expect(names).toHaveText(["Launchpad", "Files", "Mail", "Projects", "Calendar", "Tasks", "Talk", "Contacts"]);
    await expect(page.locator("#thematiq-switcher .thematiq-apps--item").first()).toHaveAttribute("href", `${NEXTCLOUD}/apps/launchpad/`);
    await expect(page.locator('#thematiq-switcher [aria-current="page"]')).toContainText("Projects");
    await page.locator("#thematiq-switcher").getByRole("link", { name: /^Projects/ }).click();
    await expect(page).toHaveURL(/\/projects/);
  });

  test("without a Nextcloud address the setting has no effect", async ({ page }) => {
    await save(page, "", true);
    try {
      await page.goto("/work_packages");
      await expect(page.locator("[data-test-selector=thematiq-brand]")).not.toHaveAttribute("href", /launchpad/);
      await page.getByRole("button", { name: "All apps and modules" }).click();
      await expect(page.locator("#thematiq-switcher .thematiq-apps--name", { hasText: "Launchpad" })).toHaveCount(0);
    } finally {
      await save(page, NEXTCLOUD, true);
    }
  });
});
