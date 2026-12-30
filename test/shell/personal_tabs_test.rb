# frozen_string_literal: true

require "test_helper"
require "open_project/thematiq/shell/app_row"

# The tabs a person drags onto the bar. The dragging itself is in test/e2e/specs/launchpad.spec.js.
class PersonalTabsTest < Minitest::Test
  Menu = OpenProject::Thematiq::Shell::LaunchpadMenu
  AppRow = OpenProject::Thematiq::Shell::AppRow

  def test_only_apps_of_the_menu_are_kept_each_once_and_at_most_six
    assert_equal %w[mail files], Menu.clean(["mail", "files", "mail", "<b>", "admin", nil, 3, { "a" => 1 }])
    assert_equal Menu.keys.first(6), Menu.clean(Menu.keys)
    assert_equal [], Menu.clean(nil)
  end

  def test_the_row_of_a_person_is_theirs_also_without_openproject_and_also_empty
    assert_equal %w[mail files], Menu.tabs(%w[mail files], %w[launchpad projects])
    assert_equal [], Menu.tabs([], %w[launchpad projects])
  end

  def test_without_an_own_row_it_is_the_administrators_with_openproject_in_it
    assert_equal %w[launchpad files projects], Menu.tabs(nil, %w[launchpad files projects])
    assert_equal %w[launchpad projects], Menu.tabs(nil, %w[launchpad files])
    row = Menu.tabs(nil, Menu.keys - %w[projects])
    assert_equal 6, row.size
    assert_includes row, "projects"
  end

  def test_the_administrator_has_as_many_places_as_a_person
    assert_equal 6, AppRow.max(launchpad: true)
    assert_equal AppRow::MAX, AppRow.max
    store = OpenProject::Thematiq::Store.new(backend: MemoryBackend.new({ "launchpad_start" => true }))
    assert store.save_top_bar_apps("custom", Menu.keys.first(6))
    refute store.save_top_bar_apps("custom", Menu.keys.first(7))
  end

  def test_every_app_has_a_name_of_its_own_in_nextcloud_and_comes_back_the_same
    apps = Menu.to_apps(Menu.keys)
    assert_equal Menu.keys.size, apps.uniq.size
    assert_equal Menu.keys, Menu.from_apps(apps)
    assert_equal %w[launchpad integration_openproject activity files office photos circles mail openregister dossiq pipelinq spreed calendar contacts tasks], apps
    assert_equal %w[files projects], Menu.from_apps(["files", "dashboard", nil, 4, "integration_openproject"])
  end

  def test_a_name_is_one_line_of_at_most_255_characters_or_nothing
    assert_equal "Anna de Vries", Menu.clean_name("  Anna\n de\tVries ")
    assert_equal 255, Menu.clean_name("a" * 400).size
    [nil, "", " \n "].each { |empty| assert_nil Menu.clean_name(empty) }
  end

  def test_the_answer_is_only_for_someone_signed_in_and_names_no_user
    source = File.read(File.expand_path("../../app/controllers/thematiq/tabs_controller.rb", __dir__))
    assert_includes source, "before_action :require_login"
    refute_match(/params\[:user|skip_before_action|protect_from_forgery/, source)
  end
end
