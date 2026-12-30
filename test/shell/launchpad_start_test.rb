# frozen_string_literal: true

require "test_helper"
require "yaml"
require "open_project/thematiq/bundle"
require "open_project/thematiq/shell/nextcloud_apps"
require "open_project/thematiq/shell/app_row"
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

  def test_launchpad_is_only_in_its_own_menu
    refute_includes Shell::NextcloudApps.list.map(&:key), :launchpad
    assert_equal %i[launchpad projects], Shell::LaunchpadMenu::ENTRIES.first(2).map(&:key)
    assert_equal "https://cloud.example.org/apps/launchpad/",
                 Shell::NextcloudApps.url_for(Shell::NextcloudApps::LAUNCHPAD, "https://cloud.example.org")
  end

  def test_the_configuration_file_carries_the_choice
    assert_includes OpenProject::Thematiq::Bundle::SETTING_KEYS, "launchpad_start"
  end

  def test_every_app_of_the_menu_has_a_name_an_icon_and_a_path_of_its_own
    names = YAML.load_file(File.join(ROOT, "config/locales/en.yml")).dig("en", "thematiq", "shell", "launchpad", "apps")
    entries = Shell::LaunchpadMenu::ENTRIES
    assert_equal entries.map { |entry| entry.key.to_s }, names.keys
    assert_equal [:projects], entries.select { |entry| entry.path.nil? }.map(&:key), "only OpenProject itself has no path"
    entries.each do |entry|
      assert_match(%r{\A/apps/[a-z/]+\z}, entry.path, entry.key) if entry.path
      assert_match(/\A[MmLlHhVvCcSsQqTtAaZz0-9 .,-]+\z/, entry.icon, entry.key)
    end
  end

  def test_the_tabs_are_apps_of_the_menu_and_an_administrator_can_pick_only_those
    keys = Shell::LaunchpadMenu::ENTRIES.map { |entry| entry.key.to_s }
    assert_empty Shell::LaunchpadMenu::DEFAULT_TABS - keys
    assert_equal keys, Shell::AppRow.known(launchpad: true)
    assert_equal Shell::AppRow::KNOWN, Shell::AppRow.known

    store = OpenProject::Thematiq::Store.new(backend: MemoryBackend.new({}))
    refute store.save_top_bar_apps("custom", %w[launchpad dossiq projects])
    store.save_launchpad_start(true)
    assert store.save_top_bar_apps("custom", %w[launchpad dossiq projects])
  end

  def test_the_look_of_launchpad_waits_for_its_brand_block
    css = source("stylesheets/shell/80-launchpad.css").gsub(%r{/\*.*?\*/}m, "")
    css.scan(/(?:\A|[{}])\s*([^{}@]+)\{/).flatten.each do |selectors|
      assert_match(/launchpad|thematiq-new|thematiq-brand--set-/, selectors, selectors.strip)
    end
  end

  def test_every_menu_keeps_its_list
    refute_includes source("lib/open_project/thematiq/shell/project_menu.rb"), "launchpad_start?"
    refute_includes source("lib/open_project/thematiq/shell/top_bar.rb"), "projects_top_menu", "the project switcher is not in the top bar"
  end
end
