# frozen_string_literal: true

require "test_helper"
require "yaml"
require "open_project/thematiq/bundle"
require "open_project/thematiq/shell/nextcloud_apps"
require "open_project/thematiq/shell/core_guard"

# Launchpad as the start page: what is stored, and what the lists show. The pages themselves are in test/e2e/specs/launchpad.spec.js.
class LaunchpadStartTest < Minitest::Test
  Shell = OpenProject::Thematiq::Shell
  ROOT = File.expand_path("../..", __dir__)

  def source(path) = File.read(File.join(ROOT, path))

  def test_it_is_off_until_an_administrator_turns_it_on
    backend = MemoryBackend.new({})
    store = OpenProject::Thematiq::Store.new(backend:)

    refute_predicate store, :launchpad_start?
    store.save_launchpad_start(true)
    assert_predicate store, :launchpad_start?
    assert_equal true, backend.data["launchpad_start"]
    store.save_launchpad_start(false)
    refute_predicate store, :launchpad_start?
    assert_nil backend.data["launchpad_start"]
  end

  def test_launchpad_is_first_in_the_list_only_then
    refute_includes Shell::NextcloudApps.list.map(&:key), :launchpad
    assert_equal :launchpad, Shell::NextcloudApps.list(launchpad: true).first.key
    assert_equal "https://cloud.example.org/apps/launchpad/",
                 Shell::NextcloudApps.url_for(Shell::NextcloudApps::LAUNCHPAD, "https://cloud.example.org")
  end

  def test_the_configuration_file_carries_the_choice
    assert_includes OpenProject::Thematiq::Bundle::SETTING_KEYS, "launchpad_start"
  end

  def test_every_menu_keeps_its_list
    refute_includes source("lib/open_project/thematiq/shell/project_menu.rb"), "launchpad_start?"
    refute_includes source("lib/open_project/thematiq/shell/top_bar.rb"), "projects_top_menu", "the project switcher is not in the top bar"
  end
  # Scenario "Turning it on": the logo leads to Launchpad, and the change log records the switch in its own words.
  def test_scenario_turning_it_on
    store = OpenProject::Thematiq::Store.new(backend: MemoryBackend.new({}))
    store.save_nextcloud_url("https://cloud.example.org")

    assert store.save_launchpad_start(true), "turning it on is a change"
    refute store.save_launchpad_start(true), "saving it on again is not"
    assert_equal "https://cloud.example.org/apps/launchpad/",
                 Shell::NextcloudApps.url_for(Shell::NextcloudApps::LAUNCHPAD, store.nextcloud_url)

    texts = YAML.load_file(File.join(ROOT, "config/locales/en.yml")).dig("en", "thematiq")
    assert_equal "Launchpad becomes the start page.", texts.dig("bundle", "changes", "launchpad_start_on")
    assert_equal "Changed the start page", texts.dig("history", "actions", "launchpad_start")
    controller = source("app/controllers/thematiq/admin_controller.rb")
    assert_includes controller, 'record_change("launchpad_start"'
    assert_includes controller, "thematiq.bundle.changes.launchpad_start_on"
    assert_includes source("app/models/thematiq/change.rb"), " launchpad_start]"
  end

  # Scenario "Without an address it has no effect": Shell.launchpad_start? asks for the address too.
  def test_scenario_without_an_address_it_has_no_effect
    assert_match(/LAUNCHPAD_START_SETTING\] == true && !nextcloud_url\.nil\?/, source("lib/open_project/thematiq/shell.rb"))
    assert_includes source("lib/open_project/thematiq/shell/top_bar.rb"), "return configurable_home_url unless Shell.launchpad_start?"
  end

  # Scenario "Bundle with a broken value": "maybe" is refused, with its own message, and nothing is written.
  def test_scenario_bundle_with_a_broken_value
    bundle = OpenProject::Thematiq::Bundle.build(settings: { "launchpad_start" => "maybe" }, scopes: [], plugin_version: "0.1.0")
    error = assert_raises(OpenProject::Thematiq::Bundle::Refused) do
      OpenProject::Thematiq::Bundle.read(OpenProject::Thematiq::Bundle.dump(bundle), catalogue: OpenProject::Thematiq::Catalogue.bundled)
    end
    assert_equal "launchpad_start", error.code
    assert_includes source("app/controllers/thematiq/admin_controller.rb"), "nextcloud_url launchpad_start top_bar_apps"

    [true, false, nil].each do |value|
      ok = OpenProject::Thematiq::Bundle.build(settings: { "launchpad_start" => value }, scopes: [], plugin_version: "0.1.0")
      OpenProject::Thematiq::Bundle.read(OpenProject::Thematiq::Bundle.dump(ok), catalogue: OpenProject::Thematiq::Catalogue.bundled)
    end
  end
end
