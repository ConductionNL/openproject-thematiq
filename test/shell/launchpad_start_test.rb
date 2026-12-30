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
end
