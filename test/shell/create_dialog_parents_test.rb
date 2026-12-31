# frozen_string_literal: true

require "test_helper"
require "open_project/thematiq/shell/create_dialog_fields"

# The Parent field offers work packages of the project and its ancestors, of the types other plugins allow, and the
# Assignee field starts with the person when they may be assigned (#250).
class CreateDialogParentsTest < Minitest::Test
  Fields = OpenProject::Thematiq::Shell::CreateDialogFields
  ROOT = File.expand_path("../..", __dir__)
  SOURCE = File.read(File.join(ROOT, "lib/open_project/thematiq/shell/create_dialog_fields.rb"))

  Type = Struct.new(:id, :name, :register)

  TASK = Type.new(1, "Task", false)
  EPIC = Type.new(5, "Epic", false)
  RISK = Type.new(9, "Risk", true)
  TYPES = [TASK, EPIC, RISK].freeze

  def setup
    Fields.reset_parent_filters!
  end

  def teardown
    Fields.reset_parent_filters!
  end

  def register_portfoliq_filter
    Fields.register_parent_filter(:portfoliq) { |types| types.reject(&:register) }
  end

  # Scenario "Register types are not parents": the epic #521 is offered, the risk #530 is not.
  def test_scenario_register_types_are_not_parents
    register_portfoliq_filter

    allowed = Fields.parent_types(TYPES)
    assert_equal [TASK, EPIC], allowed
    filters = Fields.parent_candidate_filters([12, 3], allowed.map(&:id))
    assert_equal({ name: "type", operator: "=", values: %w[1 5] }, filters.last)
    refute_includes filters.last[:values], "9"
  end

  def test_parents_come_from_the_project_and_its_ancestors
    assert_equal [{ name: "project", operator: "=", values: %w[12 3] }], Fields.parent_candidate_filters([12, 3])
    assert_includes SOURCE, "project.self_and_ancestors.visible(User.current)"
    assert_includes SOURCE, "filters: thematiq_parent_filters"
  end

  def test_without_a_filter_every_type_may_be_a_parent
    assert_equal TYPES, Fields.parent_types(TYPES)
    assert_includes SOURCE, "CreateDialogFields.parent_filters.empty? ? nil"
  end

  def test_a_filter_that_keeps_no_type_offers_no_parent
    Fields.register_parent_filter(:none) { |_types| [] }

    assert_equal({ name: "type", operator: "=", values: ["0"] }, Fields.parent_candidate_filters([1], []).last)
    assert_empty Fields.parent_types(TYPES)
  end

  def test_a_filter_cannot_add_types_and_filters_chain
    Fields.register_parent_filter(:a) { |types| types + [Type.new(99, "Extra", false)] }
    Fields.register_parent_filter(:b) { |types| types - [TASK] }

    assert_equal [EPIC, RISK], Fields.parent_types(TYPES)
  end

  def test_a_filter_that_raises_is_skipped
    Fields.register_parent_filter(:broken) { |_types| raise "no table" }
    Fields.register_parent_filter(:nil) { |_types| nil }
    register_portfoliq_filter

    assert_equal [TASK, EPIC], Fields.parent_types(TYPES)
  end

  def test_a_second_registration_under_the_same_key_replaces_the_first
    Fields.register_parent_filter(:portfoliq) { |_types| [] }
    register_portfoliq_filter

    assert_equal 1, Fields.parent_filters.size
    assert_equal [TASK, EPIC], Fields.parent_types(TYPES)
  end

  def test_a_parent_filter_needs_a_block
    assert_raises(ArgumentError) { Fields.register_parent_filter(:empty) }
  end

  # Scenario "Assigned to me": Anke may be assigned, so the dialog starts with her.
  def test_scenario_assigned_to_me
    assert_equal 7, Fields.default_assignee_id(nil, 7, true)
    assert_includes SOURCE, "inputValue: thematiq_default_assignee_id"
    assert_includes SOURCE, "::Principal.possible_assignee(project).exists?(id: User.current.id)"
  end

  def test_an_assignee_already_set_stays_and_nobody_when_the_person_may_not_be_assigned
    assert_equal 4, Fields.default_assignee_id(4, 7, true)
    assert_nil Fields.default_assignee_id(nil, 7, false)
  end

  def test_the_extension_point_is_documented
    assert_includes File.read(File.join(ROOT, "docs/shell-structure.md")), "CreateDialogFields.register_parent_filter"
  end
end
