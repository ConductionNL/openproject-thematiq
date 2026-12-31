# frozen_string_literal: true

require "test_helper"
require "open_project/thematiq/shell/app_row"
require "open_project/thematiq/shell/app_switcher"

# The extension point another plugin uses to narrow the app menu per user (#218): openproject-portfoliq's
# Simplified mode keeps only Home, Projects, Hours and Notifications for an occasional user.
class AppSwitcherFilterTest < Minitest::Test
  Shell = OpenProject::Thematiq::Shell
  AppSwitcher = Shell::AppSwitcher
  ROOT = File.expand_path("../..", __dir__)

  Person = Struct.new(:login, :simplified)

  SIMPLE = %w[home projects my_time_tracking notifications].freeze
  KEYS = %w[files mail home my_page my_time_tracking projects work_packages gantt boards].freeze

  def setup
    AppSwitcher.reset_filters!
  end

  def teardown
    AppSwitcher.reset_filters!
  end

  def occasional = Person.new("ann", true)
  def regular = Person.new("bob", false)

  def register_simplified_mode
    AppSwitcher.register_filter { |user, keys| user.simplified ? keys & SIMPLE : keys }
  end

  def columns
    [{ id: "nextcloud", title: "Nextcloud", entries: [{ key: "files" }, { key: "mail" }] },
     { id: "openproject", title: "OpenProject",
       entries: %w[home my_page my_time_tracking projects work_packages].map { |key| { key: } } }]
  end

  def test_scenario_a_registered_filter_keeps_only_its_entries_for_that_user
    register_simplified_mode

    assert_equal %w[home my_time_tracking projects], AppSwitcher.filter_keys(occasional, KEYS)
    filtered = AppSwitcher.filter_columns(occasional, columns)
    assert_equal ["openproject"], filtered.map { |column| column[:id] }, "the emptied Nextcloud column goes"
    assert_equal %w[home my_time_tracking projects], filtered.first[:entries].map { |entry| entry[:key] }
  end

  def test_scenario_other_users_keep_an_unchanged_menu
    register_simplified_mode

    assert_equal KEYS, AppSwitcher.filter_keys(regular, KEYS)
    assert_equal columns, AppSwitcher.filter_columns(regular, columns)
  end

  def test_scenario_no_filter_leaves_the_menu_as_before
    assert_empty AppSwitcher.filters
    assert_equal KEYS, AppSwitcher.filter_keys(occasional, KEYS)
    assert_equal columns, AppSwitcher.filter_columns(occasional, columns)
  end

  def test_a_filter_cannot_add_or_reorder_entries
    AppSwitcher.register_filter { |_user, _keys| %w[projects admin home] }

    assert_equal %w[home projects], AppSwitcher.filter_keys(regular, KEYS)
  end

  def test_filters_run_in_order_and_each_sees_what_the_last_kept
    seen = nil
    AppSwitcher.register_filter { |_user, keys| keys - %w[files mail] }
    AppSwitcher.register_filter(lambda { |_user, keys|
      seen = keys
      keys - %w[gantt]
    })

    assert_equal %w[home my_page my_time_tracking projects work_packages boards], AppSwitcher.filter_keys(regular, KEYS)
    refute_includes seen, "files"
  end

  def test_a_broken_filter_is_skipped_and_the_menu_stays
    AppSwitcher.register_filter { |_user, _keys| raise "no settings table" }
    AppSwitcher.register_filter { |_user, _keys| nil }

    assert_equal KEYS, AppSwitcher.filter_keys(occasional, KEYS)
  end

  def test_a_filter_must_be_callable
    assert_raises(ArgumentError) { AppSwitcher.register_filter("home") }
    assert_empty AppSwitcher.filters
  end

  def test_symbol_keys_from_a_filter_count
    AppSwitcher.register_filter { |_user, _keys| %i[home] }

    assert_equal ["home"], AppSwitcher.filter_keys(regular, KEYS)
  end

  def test_the_list_and_the_row_of_tiles_both_apply_the_filters
    switcher = File.read(File.join(ROOT, "lib/open_project/thematiq/shell/app_switcher.rb"))
    top_bar = File.read(File.join(ROOT, "lib/open_project/thematiq/shell/top_bar.rb"))

    assert_includes switcher, "AppSwitcher.filter_columns(User.current, columns)"
    assert_includes top_bar, "all.slice(*AppSwitcher.filter_keys(User.current, all.keys))"
  end

  def test_the_extension_point_is_documented
    docs = File.read(File.join(ROOT, "docs/shell-structure.md"))

    assert_includes docs, "Shell::AppSwitcher.register_filter"
  end
end
