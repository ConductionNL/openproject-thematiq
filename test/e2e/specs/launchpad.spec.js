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

  test("a person drags apps on and off the bar, Projects too, at most six, and it stays that way", async ({ page }) => {
    const names = () => page.locator(".thematiq-app-row a").allTextContents();
    const saved = () => page.waitForResponse((response) => response.url().endsWith("/thematiq/tabs") && response.ok());
    const open = () => page.getByRole("button", { name: "All apps and modules" }).click();
    const drag = async (from, x, y, up = true) => {
      const box = await from.boundingBox();
      await page.mouse.move(box.x + 20, box.y + 20);
      await page.mouse.down();
      await page.mouse.move(box.x + 30, box.y + 28, { steps: 3 });
      await page.mouse.move(x, y, { steps: 6 });
      if (up) await page.mouse.up();
    };
    const tile = (key) => page.locator(`#thematiq-switcher [data-thematiq-app="${key}"]`);
    const tab = (key) => page.locator(`.thematiq-app-row [data-thematiq-tab="${key}"]`);
    const ghost = page.locator(".thematiq-launchpad--ghost");

    await page.goto("/projects");
    await page.waitForLoadState("load");
    const start = await page.locator(".thematiq-app-row a").evaluateAll((links) => links.map((a) => a.dataset.thematiqTab));

    // Projects off the bar, and back.
    await Promise.all([saved(), drag(tab("projects"), 700, 500)]);
    await expect(tab("projects")).toHaveCount(0);
    await expect(page).toHaveURL(/\/projects$/);
    await page.reload();
    await expect(tab("projects")).toHaveCount(0);
    await open();
    await drag(tile("projects"), 900, 30, false);
    await expect(ghost).toContainText("Drop to pin");
    await Promise.all([saved(), page.mouse.up()]);
    await expect(page.locator("#thematiq-switcher")).toBeVisible();
    await expect(tab("projects")).toHaveAttribute("aria-current", "page");
    await page.reload();
    await expect(tab("projects")).toBeVisible();

    // Up to six. The seventh is refused, and the reason is on the screen.
    await open();
    for (const key of ["teams", "office", "photos", "nextcloud_activity"]) {
      if ((await names()).length < 6) await Promise.all([saved(), drag(tile(key), 900, 30)]);
    }
    expect((await names()).length).toBe(6);
    await expect(page.locator(".thematiq-app-row a[target]")).toHaveCount(0);
    const other = page.locator("#thematiq-switcher .thematiq-launchpad--app:visible");
    const pinned = await page.locator(".thematiq-app-row a").evaluateAll((links) => links.map((a) => a.dataset.thematiqTab));
    const free = (await other.evaluateAll((links) => links.map((a) => a.dataset.thematiqApp))).find((key) => !pinned.includes(key));
    await drag(tile(free), 900, 30, false);
    await expect(ghost).toContainText("at most 6 apps");
    await page.mouse.up();
    expect((await names()).length).toBe(6);

    // By keyboard: off, on, and one place to the left.
    await tile(pinned[5]).focus();
    await Promise.all([saved(), page.keyboard.press("Alt+p")]);
    expect((await names()).length).toBe(5);
    await tile(free).focus();
    await Promise.all([saved(), page.keyboard.press("Alt+p")]);
    await expect(page.locator("[data-thematiq-tabs-note]")).toContainText("pinned to the top bar");
    await page.keyboard.press("Escape");
    await tab(free).focus();
    await Promise.all([saved(), page.keyboard.press("Alt+ArrowLeft")]);
    await expect(tab(free)).toBeFocused();
    const order = await names();
    await page.reload();
    expect(await names()).toEqual(order);

    // What cannot be saved goes back.
    await page.route("**/thematiq/tabs", (route) => route.fulfill({ status: 500 }));
    await tab(free).focus();
    await page.keyboard.press("Alt+p");
    await expect(page.locator("#thematiq-tabs-live")).toContainText("could not be saved");
    expect(await names()).toEqual(order);
    await page.unroute("**/thematiq/tabs");

    await page.evaluate((tabs) => fetch("/thematiq/tabs", { method: "POST", body: JSON.stringify({ tabs }), headers: { "Content-Type": "application/json", "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content } }), start);
  });

  test("a bar changed from Nextcloud shows in a page that was open, and only names the menu knows are kept", async ({ page, playwright, baseURL }) => {
    await page.goto("/projects");
    const headers = { "X-Requested-With": "XMLHttpRequest" };
    const before = await (await page.request.get("/api/v3/thematiq_bar")).json();
    expect(before.known).toContain("integration_openproject");
    const bar = await page.request.post("/api/v3/thematiq_bar", { headers, data: { apps: ["spreed", "dashboard", "integration_openproject", "spreed"] } });
    expect(bar.status()).toBe(200);
    expect((await bar.json()).apps).toEqual(["spreed", "integration_openproject"]);
    await page.waitForTimeout(1100);
    await page.evaluate(() => document.dispatchEvent(new Event("visibilitychange")));
    await expect(page.locator(".thematiq-app-row a")).toHaveText(["Talk", "Projects"]);
    expect((await page.request.post("/api/v3/thematiq_bar", { headers, data: { apps: "files" } })).status()).toBe(400);
    await page.request.post("/api/v3/thematiq_bar", { headers, data: { apps: before.apps || ["launchpad", "files", "integration_openproject"] } });

    const nobody = await playwright.request.newContext({ baseURL, storageState: { cookies: [], origins: [] } });
    expect((await nobody.get("/api/v3/thematiq_bar")).status()).toBeGreaterThanOrEqual(401);
    await nobody.dispose();
  });

  test("a tab dragged along the bar keeps its new place, and Escape puts it back", async ({ page }) => {
    await page.goto("/projects");
    const headers = { "X-Requested-With": "XMLHttpRequest" };
    const before = await (await page.request.get("/api/v3/thematiq_bar")).json();
    await page.request.post("/api/v3/thematiq_bar", { headers, data: { apps: ["files", "mail", "integration_openproject"] } });
    await page.reload();
    const tabs = page.locator(".thematiq-app-row a");
    await expect(tabs).toHaveText(["Files", "Mail", "Projects"]);
    const drag = async () => {
      const from = await tabs.nth(0).boundingBox();
      const to = await tabs.nth(2).boundingBox();
      await page.mouse.move(from.x + from.width / 2, from.y + from.height / 2);
      await page.mouse.down();
      await page.mouse.move(to.x + to.width - 4, from.y + from.height / 2, { steps: 10 });
      await expect(tabs).toHaveText(["Mail", "Projects", "Files"]);
    };

    await drag();
    await page.keyboard.press("Escape");
    await page.mouse.up();
    await expect(tabs).toHaveText(["Files", "Mail", "Projects"]);

    await drag();
    const saved = page.waitForResponse((response) => response.url().endsWith("/thematiq/tabs") && response.request().method() === "POST");
    await page.mouse.up();
    expect((await saved).status()).toBe(200);
    await expect(page).toHaveURL(/\/projects/);
    await page.reload();
    await expect(tabs).toHaveText(["Mail", "Projects", "Files"]);
    await page.request.post("/api/v3/thematiq_bar", { headers, data: { apps: before.apps || ["launchpad", "files", "integration_openproject"] } });
  });

  test("the account button has the name from Nextcloud, as text, and only there", async ({ page }) => {
    const headers = { "X-Requested-With": "XMLHttpRequest" };
    const name = page.locator(".thematiq-account-menu--button .thematiq-account--name");
    await page.goto("/projects");
    const own = await name.textContent();
    const answer = await page.request.post("/api/v3/thematiq_bar", { headers, data: { name: "Zoë <b>Quist</b>" } });
    expect((await answer.json()).name).toBe("Zoë <b>Quist</b>");
    await page.reload();
    await expect(name).toHaveText("Zoë <b>Quist</b>");
    await expect(page.locator(".thematiq-account-menu--button .op-avatar")).toHaveText(/^Z/);
    expect((await (await page.request.get("/api/v3/users/me")).json()).name).toBe(own);
    expect((await page.request.post("/api/v3/thematiq_bar", { headers, data: { name: ["x"] } })).status()).toBe(400);
    await page.request.post("/api/v3/thematiq_bar", { headers, data: { name: "" } });
    await page.reload();
    await expect(name).toHaveText(own);
  });

  test("on a phone the menu button opens the menu with the project switcher", async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 800 });
    await page.goto("/projects");
    await page.locator("#menu-toggle--expand-button").click();
    await expect(page.locator("#main-menu #projects-menu")).toBeVisible();
    await expect(page.locator("#main-menu ul.menu_root")).toBeVisible();
  });
});
