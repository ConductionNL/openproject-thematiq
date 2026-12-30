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

  test("the bar is Launchpad's: Projects beside the logo with OpenProject over it, and its tabs with Projects as the current one", async ({ page }) => {
    for (const path of ["/projects", "/work_packages"]) {
      await page.goto(path);
      const brand = page.locator("[data-test-selector=thematiq-brand]");
      await expect(brand).toHaveAttribute("href", `${NEXTCLOUD}/apps/launchpad/`);
      await expect(brand.locator(".thematiq-brand--organisation")).toHaveText("OpenProject");
      await expect(brand.locator(".thematiq-brand--app")).toHaveText("Projects");
      const tabs = page.locator(".thematiq-app-row a");
      await expect(tabs.first()).toHaveAttribute("href", `${NEXTCLOUD}/apps/launchpad/`);
      await expect(page.locator('.thematiq-app-row [aria-current="page"]')).toHaveText("Projects");
    }
    const names = await page.locator(".op-app-header .op-app-menu").evaluate((menu) => [...menu.querySelectorAll(".thematiq-brand--link, .Button--iconOnly, .thematiq-app-row")].map((e) => Math.round(e.getBoundingClientRect().left)));
    expect(names).toEqual([...names].sort((a, b) => a - b));
  });

  test("the app menu holds the apps of Launchpad, with Projects as the current one, and the rest under More", async ({ page }) => {
    await page.goto("/work_packages");
    await page.getByRole("button", { name: "All apps and modules" }).click();
    const menu = page.locator("#thematiq-switcher");
    const shown = menu.locator(".thematiq-launchpad--app:visible .thematiq-launchpad--name");
    await expect(shown).toHaveText(["Launchpad", "Projects", "Activity", "Files", "Office", "Photos", "Teams", "Mail"]);
    await expect(menu.getByRole("link", { name: "Launchpad" })).toHaveAttribute("href", `${NEXTCLOUD}/apps/launchpad/`);
    await expect(menu.locator('[aria-current="page"]')).toHaveText("Projects");
    const more = menu.locator(".thematiq-launchpad--more");
    await more.click();
    await expect(more).toHaveAttribute("aria-expanded", "true");
    await expect(shown).toHaveCount(14);
    await more.click();
    await expect(shown).toHaveCount(8);
    await menu.getByRole("link", { name: "Projects" }).click();
    await expect(page).toHaveURL(/\/projects/);
  });

  test("the apps, the tabs and the logo open in the same tab", async ({ page }) => {
    await page.route(`${NEXTCLOUD}/**`, (route) => route.fulfill({ contentType: "text/html", body: "<title>Nextcloud</title>" }));
    const open = [
      ["/apps/mail/", async () => { await page.getByRole("button", { name: "All apps and modules" }).click(); await page.locator('#thematiq-switcher [data-thematiq-app="mail"]').click(); }],
      ["/apps/files/", async () => page.locator(".thematiq-app-row a", { hasText: "Files" }).click()],
      ["/apps/launchpad/", async () => page.locator("[data-test-selector=thematiq-brand]").click()],
    ];
    for (const [path, click] of open) {
      await page.goto("/projects", { waitUntil: "load" });
      await expect(page.locator(".op-app-header a[data-thematiq-same-tab][rel]").first()).toBeAttached();
      await expect(page.locator(".op-app-header a[data-thematiq-same-tab][target], .op-app-header a[data-thematiq-same-tab][aria-describedby]")).toHaveCount(0);
      await click();
      await expect(page).toHaveURL(`${NEXTCLOUD}${path}`);
      expect(page.context().pages()).toHaveLength(1);
    }
  });

  test("Create holds what OpenProject can create here, and opens its dialog", async ({ page }) => {
    await page.goto("/projects/demo-project");
    await page.getByRole("button", { name: "All apps and modules" }).click();
    const create = page.locator(".thematiq-launchpad--create");
    await expect(create.getByRole("link", { name: "Project", exact: true })).toBeVisible();
    await create.getByRole("button", { name: "More" }).click();
    await expect(create.getByRole("link", { name: "Invite user" })).toBeVisible();
    await create.getByRole("link", { name: "Task", exact: true }).click();
    await expect(page.locator("#thematiq-switcher")).toBeHidden();
    await expect(page.locator("#create-work-package-dialog")).toBeVisible();
  });

  test("on a phone the menu button opens the menu with the project switcher", async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 800 });
    await page.goto("/projects");
    await page.locator("#menu-toggle--expand-button").click();
    await expect(page.locator("#main-menu #projects-menu")).toBeVisible();
    await expect(page.locator("#main-menu ul.menu_root")).toBeVisible();
  });
});
