// Launchpad as the start page: the menu beside the page stays, the app switcher is the menu of Launchpad, the way back.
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

  test("a page outside a project has the menu for all projects, and the views as pills", async ({ page }) => {
    for (const path of ["/projects", "/work_packages", "/meetings", "/news", "/"]) {
      await page.goto(path);
      const menu = page.locator("#main-menu ul.menu_root");
      await expect(menu).toBeVisible();
      await expect(menu.getByRole("link", { name: "Work packages" }).first()).toBeVisible();
      await expect(page.locator("#main-menu #projects-menu")).toContainText("All projects");
    }
    await page.goto("/work_packages");
    await expect(page.locator(".thematiq-views a").first()).toBeVisible();
  });

  test("the project switcher has the same place in and outside a project, and not in the bar", async ({ page }) => {
    await page.goto("/projects");
    const button = page.locator("#main-menu #projects-menu");
    await expect(page.locator(".op-app-header #projects-menu")).toHaveCount(0);
    await expect(button).toContainText("All projects");
    const outside = await button.boundingBox();
    await button.click();
    await page.locator("[data-test-selector=op-header-project-select]").getByText("Demo project").click();
    await expect(page).toHaveURL(/\/projects\/demo-project/);
    await expect(page.locator("#main-menu ul.menu_root")).toBeVisible();
    await expect(button).toContainText("Demo project");
    const inside = await button.boundingBox();
    expect([inside.x, inside.y, inside.width]).toEqual([outside.x, outside.y, outside.width]);
  });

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

  test("on a phone the menu button opens the menu with the project switcher", async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 800 });
    await page.goto("/projects");
    await page.locator("#menu-toggle--expand-button").click();
    await expect(page.locator("#main-menu #projects-menu")).toBeVisible();
    await expect(page.locator("#main-menu ul.menu_root")).toBeVisible();
  });
});
