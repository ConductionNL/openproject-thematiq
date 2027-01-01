// Account settings drawn by Thematiq (Pages::Account, #249): the profile, the Notifications card that summarises
// core's notification settings, and core's own page with ?classic=1.
const { test, expect } = require("@playwright/test");
const { config } = require("../support/env");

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

  // Scenario "Saving the job title": a user attribute mapped as Job title saves through core's form and shows again.
  // The test makes its own user attribute and removes it, with the mapping, afterwards.
  test("the job title saves through core's form into the mapped user attribute", async ({ page }) => {
    const name = `E2E job title ${Date.now()}`;
    const value = "Release train engineer";
    await page.goto("/my/account");
    const token = await page.locator('meta[name="csrf-token"]').getAttribute("content");
    // Since OpenProject 17.9 a user attribute lives under Administration > Users and belongs to a section.
    const settings = await (await page.request.get("/admin/settings/user_custom_fields")).text();
    const section = (settings.match(/user_custom_fields\/new\?[^"]*?custom_field_section_id=(\d+)/) || [])[1];
    expect(section, "core offers a section for user attributes").toMatch(/^\d+$/);
    const created = await page.request.post("/admin/settings/user_custom_fields", {
      form: { type: "UserCustomField", "custom_field[name]": name, "custom_field[field_format]": "string",
              "custom_field[custom_field_section_id]": section, "custom_field[editable]": "1", "custom_field[admin_only]": "0",
              authenticity_token: token }
    });
    expect(created.status(), "core creates the user attribute").toBeLessThan(400);

    await page.goto("/admin/thematiq#thematiq-profile-attributes");
    const select = page.locator("#thematiq-profile-job_title");
    const id = await select.locator("option", { hasText: name }).getAttribute("value");
    expect(id, "the new user attribute is offered").toMatch(/^\d+$/);
    try {
      await select.selectOption(id);
      await page.locator("#thematiq-profile-form").getByRole("button", { name: "Save profile attributes" }).click();
      await expect(page.locator("#thematiq-profile-job_title")).toHaveValue(id);

      await page.goto("/my/account");
      const field = page.locator('[data-thematiq-profile="job_title"]');
      await expect(field).toHaveAttribute("name", `user[custom_field_values][${id}]`);
      await field.fill(value);
      // The browser submits nothing while a required field is empty or invalid; name the field when that happens.
      const invalid = await page.locator("#thematiq-account-form").evaluate((form) =>
        [...form.elements].filter((el) => el.willValidate && !el.checkValidity()).map((el) => `${el.name}: ${el.validationMessage}`));
      expect(invalid, "every field of the form is valid").toEqual([]);
      const saved = page.waitForResponse((response) =>
        response.request().method() === "POST" && new URL(response.url()).pathname.endsWith("/my/account"));
      await page.locator(".thematiq-account__head").getByRole("button", { name: "Save" }).click();
      // Where the instance asks for the password before saving account settings, core opens its dialog first.
      // Production builds of OpenProject render no test selectors, so the dialog is found by its id.
      const confirm = page.locator("#password-confirmation-dialog");
      const asked = await Promise.race([
        saved.then(() => false),
        confirm.locator('input[name="password_confirmation"]').waitFor({ state: "visible" }).then(() => true, () => false)
      ]);
      if (asked) {
        await confirm.locator('input[name="password_confirmation"]').fill(config.password);
        await confirm.getByRole("button", { name: "Confirm" }).click();
      }
      expect((await saved).status(), "core saves the account").toBeLessThan(400);

      await page.goto("/my/account");
      await expect(page.locator('[data-thematiq-profile="job_title"]')).toHaveValue(value);
      // Stored by core, in the user attribute itself.
      const me = await (await page.request.get("/api/v3/users/me")).json();
      expect(me[`customField${id}`]).toBe(value);
    } finally {
      await page.goto("/admin/thematiq#thematiq-profile-attributes");
      await page.locator("#thematiq-profile-job_title").selectOption("");
      await page.locator("#thematiq-profile-form").getByRole("button", { name: "Save profile attributes" }).click();
      const again = await page.locator('meta[name="csrf-token"]').getAttribute("content");
      await page.request.post(`/admin/settings/user_custom_fields/${id}`, { form: { _method: "delete", authenticity_token: again } });
    }
  });

  test("?classic=1 shows core's own page", async ({ page }) => {
    await page.goto("/my/account?classic=1");
    await expect(page.locator("[data-test-selector=thematiq-account]")).toHaveCount(0);
    await expect(page.locator("#content")).toBeVisible();
  });
});
