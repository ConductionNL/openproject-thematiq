// The shared shell: the fixed menu, the row of tiles, the merged Home, and the sizes of the canon.
const { test, expect } = require("@playwright/test");
const { config } = require("../support/env");

const WORK_PACKAGES = `/projects/${config.project}/work_packages`;

async function openWorkPackages(page) {
  await page.goto(WORK_PACKAGES);
  await expect(page.locator("table.work-package-table tbody tr").first()).toBeVisible();
}

test.describe("shell", () => {
  test("the menu has one level and the views of the module are pills on its page", async ({ page }) => {
    await openWorkPackages(page);
    const menu = page.locator("#main-menu");
    const names = () => menu.locator(".menu_root > li[data-name]").evaluateAll((rows) => rows.map((row) => row.dataset.name));
    const before = await names();
    await expect(menu.locator(".op-submenu--item-action:visible")).toHaveCount(0);
    await expect(menu.locator(".toggler")).toHaveCount(0);

    const pills = page.locator("[data-test-selector=thematiq-views]");
    await expect(pills.locator('[aria-current="page"]')).toHaveText("All open");
    await pills.getByRole("link", { name: "Overdue" }).click();
    await expect(pills.locator('[aria-current="page"]')).toHaveText("Overdue");
    expect(await names(), "the menu stays the same").toEqual(before);
  });

  test("Roadmap has its filter and its versions on the page, not under the menu", async ({ page }) => {
    await page.goto("/projects/your-scrum-project/roadmap");
    await expect(page.locator("#sidebar")).toBeHidden();
    const views = page.locator("[data-test-selector=thematiq-views]");
    await views.getByRole("link", { name: "Sprint 2" }).click();
    await expect(page.locator('[id="version-Sprint%202"]')).toBeInViewport();

    await views.getByText("Filters", { exact: true }).click();
    await views.getByRole("checkbox", { name: "Epic" }).uncheck();
    await views.getByRole("button", { name: "Apply" }).click();
    await expect(page).toHaveURL(/type_ids/);
    await views.getByText("Filters", { exact: true }).click();
    await expect(views.getByRole("checkbox", { name: "Epic" })).not.toBeChecked();
  });

  test("the current module has the light primary and no stripe", async ({ page }) => {
    for (const path of [WORK_PACKAGES, "/projects/your-scrum-project/roadmap"]) {
      await page.goto(path);
      const current = page.locator('#main-menu .thematiq-nav-fixed a[aria-current="page"]');
      await expect(current, path).toHaveCSS("border-left-color", "rgba(0, 0, 0, 0)");
      const [drawn, light] = await current.evaluate((link) => {
        const probe = document.body.appendChild(document.createElement("i"));
        probe.style.background = getComputedStyle(link).getPropertyValue("--thematiq-primary-light");
        return [getComputedStyle(link).backgroundColor, getComputedStyle(probe).backgroundColor];
      });
      expect(drawn, path).toBe(light);
    }
  });

  test("no page has breadcrumbs", async ({ page }) => {
    for (const path of ["/projects", "/projects/demo-project/work_packages", "/projects/demo-project/settings/general", "/admin/thematiq"]) {
      await page.goto(path);
      await expect(page.locator(".PageHeader-title, .toolbar-container").first()).toBeVisible();
      await expect(page.locator(".PageHeader-breadcrumbs:visible, .PageHeader-parentLink:visible, .op-breadcrumbs nav:visible"), path).toHaveCount(0);
    }
  });

  test("Home is a page of the global menu", async ({ page }) => {
    await page.goto("/projects");
    await page.locator("#main-menu").getByRole("link", { name: "Home" }).click();
    await expect(page.locator(".thematiq-home")).toBeVisible();
    await expect(page.locator('#main-menu li[data-name="home"] a')).toHaveAttribute("aria-current", "page");
    await expect(page.locator('#main-menu li[data-name="projects"]')).toBeVisible();
    await expect(page.locator("#projects-menu")).toContainText("All projects");
  });

  test("Notifications keeps the menu and shows its filters as pills", async ({ page }) => {
    await page.goto("/notifications");
    await expect(page.locator('#main-menu li[data-name="projects"]')).toBeVisible();
    await expect(page.locator("[data-test-selector=thematiq-views]").getByRole("link", { name: "Mentioned" })).toBeVisible();
  });

  test("Save as pill opens OpenProject's own Save as", async ({ page }) => {
    await openWorkPackages(page);
    await page.getByRole("button", { name: "Save as pill" }).click();
    await expect(page.locator(".spot-modal, .op-modal").getByText("Save as")).toBeVisible();
    await page.goto("/projects");
    await page.getByRole("button", { name: "Save as pill" }).click();
    await expect(page.locator("#content").getByRole("button", { name: "Save", exact: true })).toBeVisible();
  });

  test("the menu collapses to a rail of icons and stays that way", async ({ page }) => {
    await openWorkPackages(page);
    const width = () => page.locator("#main-menu").evaluate((el) => el.getBoundingClientRect().width);
    const toggle = page.locator(".main-menu--navigation-toggler");
    await toggle.click();
    await expect.poll(width).toBe(68);
    // The names are out of sight, not gone.
    const boards = page.locator("#main-menu").getByRole("link", { name: "Boards" });
    await expect(boards).toBeVisible();
    await expect(boards).toHaveAttribute("title", "Boards");
    await page.reload();
    await expect.poll(width).toBe(68);
    await toggle.click();
    await expect.poll(width).toBe(264);
  });

  test("All projects in the switcher leaves the project and keeps the module", async ({ page }) => {
    await openWorkPackages(page);
    await page.locator("#projects-menu").click();
    const row = page.locator("[data-test-selector=thematiq-all-projects]");
    await expect(row).toHaveCount(1);
    await row.click();
    await page.waitForURL((url) => url.pathname === "/work_packages");
    await expect(page.locator('#main-menu li[data-name="projects"]')).toBeVisible();
  });

  test("a project shows the icon and the name of its kind", async ({ page }) => {
    await openWorkPackages(page);
    const button = page.locator("#projects-menu");
    await expect(button.locator(".thematiq-kind[data-kind]")).toBeVisible();
    await expect(button.locator(".thematiq-project--label")).toHaveText(/\S/);
    await page.goto("/projects");
    await expect(page.locator(".projects-table--name .thematiq-kind").first()).toBeVisible();

    // The kind as text is a column, not part of the name.
    const columns = encodeURIComponent("name thematiq_kind");
    await page.goto(`/projects?columns=${columns}`);
    await expect(page.locator("#project-table thead")).toContainText(/kind/i);
    await expect(page.locator("#project-table tbody td.thematiq_kind").first()).toHaveText(/\S/);
    await page.locator("#project-table th", { hasText: /kind/i }).getByRole("button").click();
    await expect(page.getByRole("menuitem", { name: "Remove column" })).toBeVisible();
    await expect(page.getByRole("menuitem", { name: "Filter by" })).toHaveCount(0);
  });

  // The dossiq bar: the brand block, the app switcher, the search in the middle, the buttons, no tiles and no quick add.
  test("the top bar is the dossiq bar", async ({ page }) => {
    await openWorkPackages(page);
    const header = page.locator(".op-app-header");
    const brand = header.locator('[data-test-selector="thematiq-brand"]');
    await expect(brand).toBeVisible();
    await expect(brand.locator(".thematiq-brand--app")).toHaveText(/\S/);
    await expect(header.locator(".thematiq-app-row--item")).toHaveCount(0);
    const box = async (locator) => locator.first().boundingBox();
    // Quick add stays: a round button before the bell, where the create dialog opens from a type.
    const add = await box(header.locator("#op-app-header--quick-add-menu-button"));
    expect([Math.round(add.width), Math.round(add.height)]).toEqual([44, 44]);
    await expect(header.getByRole("button", { name: "All apps and modules" })).toBeVisible();

    const brandBox = await box(header.locator(".thematiq-brand"));
    expect(Math.round(brandBox.x)).toBe(14);
    expect(Math.round(brandBox.width)).toBe(237);
    const apps = await box(header.getByRole("button", { name: "All apps and modules" }));
    expect([Math.round(apps.x), Math.round(apps.width)]).toEqual([276, 40]);
    const search = await box(header.locator(".top-menu-search"));
    expect([Math.round(search.x), Math.round(search.width), Math.round(search.height)]).toEqual([437, 560, 44]);
    const bell = await box(header.locator(".op-ian-bell"));
    expect([Math.round(bell.width), Math.round(bell.height)]).toEqual([44, 44]);
  });

  test("Home shows the grid and My page leads to Home", async ({ page }) => {
    await page.goto("/");
    await expect(page.getByRole("region", { name: "Your widgets" })).toBeVisible();
    await expect(page.locator(".PageHeader-title").filter({ hasText: /Hello / })).toBeVisible();
    const response = await page.request.get("/my/page", { maxRedirects: 0 });
    expect(response.status()).toBe(302);
    expect(new URL(response.headers().location).pathname).toBe("/");
  });

  test("Home's widgets are cards on a quiet surface (OpHome)", async ({ page }) => {
    await page.goto("/");
    const card = page.locator(".thematiq-home--grid .grid--area-content.widget-box").first();
    await expect(card).toBeVisible();
    const looks = await card.evaluate((el) => {
      // What the plugin's variables resolve to on this page, through a probe that takes them.
      const probe = document.createElement("div");
      probe.style.cssText = "background: var(--thematiq-ground); border-radius: var(--thematiq-radius-lg); color: var(--thematiq-surface)";
      document.body.appendChild(probe);
      const want = getComputedStyle(probe);
      const result = {
        ground: want.backgroundColor, radius: want.borderTopLeftRadius, surface: want.color,
        page: getComputedStyle(el.closest("#content-wrapper") || el.closest("#content")).backgroundColor,
        card: getComputedStyle(el).backgroundColor, cardRadius: getComputedStyle(el).borderTopLeftRadius,
        line: getComputedStyle(el).borderTopWidth, shadow: getComputedStyle(el).boxShadow,
      };
      probe.remove();
      return result;
    });
    expect(looks.page, "the quiet surface").toBe(looks.ground);
    expect(looks.card, "the card").toBe(looks.surface);
    expect(looks.cardRadius).toBe(looks.radius);
    expect(looks.line).toBe("1px");
    expect(looks.shadow).toBe("none");
  });

  test("the sizes hold the canon", async ({ page }) => {
    await openWorkPackages(page);
    const size = (selector) => page.locator(selector).first().evaluate((el) => {
      const box = el.getBoundingClientRect();
      return { width: Math.round(box.width * 10) / 10, height: Math.round(box.height * 10) / 10 };
    });
    expect((await size(".op-app-header")).height, "top bar").toBe(68);
    expect((await size(".op-logo")).width, "brand block").toBe(237);
    expect((await size("#main-menu")).width, "sidebar").toBe(264);
    expect((await size("#main-menu .main-item-wrapper")).height, "nav item").toBe(42);
    expect((await size(".thematiq-views__pill")).height, "pill").toBe(36);
    // The Create button of the work package toolbar, OpenProject's own class for a primary button.
    const create = page.locator("button.button.-primary.add-work-package");
    await expect(create).toBeVisible();
    expect((await create.boundingBox()).height, "primary button").toBe(48);
    expect((await size("table.work-package-table tbody tr")).height, "table row").toBe(44);
    // Body text follows Nextcloud: 15 px.
    expect(await page.evaluate(() => getComputedStyle(document.body).fontSize), "body text").toBe("15px");
  });

  test("the table header is 44 px", async ({ page }) => {
    // First full test, finding 6: it measured 45, the height OpenProject gives the thead.
    await openWorkPackages(page);
    const height = await page.locator("table.work-package-table thead tr").evaluate((el) => el.getBoundingClientRect().height);
    expect(height).toBe(44);
  });

  // First full test, finding 2: on a module page the top bar was 22 px wider than a 1440 px window.
  // 1360 is where the account label still shows on other pages.
  for (const width of [1440, 1360]) {
    test(`the top bar fits the window at ${width} wide`, async ({ page }) => {
      await page.setViewportSize({ width, height: 1000 });
      await openWorkPackages(page);
      const overflow = await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth);
      expect(overflow).toBe(0);
      const bar = await page.locator(".op-app-header").evaluate((el) => el.scrollWidth - el.clientWidth);
      expect(bar, "nothing in the top bar is cut off").toBe(0);
    });
  }
});
