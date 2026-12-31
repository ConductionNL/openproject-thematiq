# frozen_string_literal: true

require "test_helper"
require "yaml"
require "open_project/thematiq/shell/project_kind"

# Without Rails there is no I18n: the names come from en.yml, as OpenProject would read them.
unless defined?(I18n)
  module I18n
    def self.t(key)
      YAML.load_file(File.expand_path("../../config/locales/en.yml", __dir__)).dig("en", *key.split("."))
    end
  end
end

class ProjectKindTest < Minitest::Test
  Kinds = OpenProject::Thematiq::Shell::ProjectKind
  ROOT = File.expand_path("../..", __dir__)
  NAMES = YAML.load_file(File.join(ROOT, "config/locales/en.yml")).dig("en", "thematiq", "shell", "project_kind")

  def key(type, value = nil) = Kinds.pick(type, value).key

  def test_without_a_way_of_working_the_kind_is_cores
    assert_equal :project, key("project")
    assert_equal :project, key("project", " ")
    assert_equal :program, key("program")
    assert_equal :portfolio, key("portfolio")
    assert_equal :project, key(nil)
  end

  def test_the_way_of_working_of_a_project
    { "Scrum" => :scrum, "Kanban" => :kanban, "SAFe" => :release_train, "Agile release train" => :release_train,
      "Waterfall" => :waterfall, "PRINCE2" => :prince2, "PM²" => :pm2, "PM2" => :pm2, "PM²-Agile" => :pm2_agile,
      "Task list" => :task_list }.each { |value, kind| assert_equal kind, key("project", value), value }
  end

  def test_an_unknown_way_of_working_keeps_the_icon_of_core_and_its_name
    kind = Kinds.pick("project", "Shape Up")

    assert_equal :project, kind.key
    assert_equal "Shape Up", kind.method_name
  end

  def test_a_program_is_a_release_train_or_a_program_and_a_portfolio_stays_one
    assert_equal :release_train, key("program", "SAFe")
    assert_equal :program, key("program", "Scrum")
    assert_equal :portfolio, key("portfolio", "SAFe")
  end

  def test_every_kind_has_a_name_and_an_icon
    assert_equal Kinds::ICONS.keys.sort - [:all], NAMES.keys.map(&:to_sym).sort
    assert_empty Kinds::METHODS.values.uniq - Kinds::ICONS.keys
  end

  def test_every_tone_has_its_colours
    css = File.read(File.join(ROOT, "stylesheets/shell/25-project-kind.css"))

    (Kinds::ICONS.values.map(&:first).uniq - [:neutral]).each { |tone| assert_includes css, ".thematiq-kind--#{tone} {" }
  end

  # The labels of the scenarios in openspec/changes/project-kinds/specs/project-kinds/spec.md, through Kind#label.
  def label(type, value = nil) = Kinds.pick(type, value).label

  def test_scenario_a_scrum_team
    assert_equal :scrum, key("project", "Scrum")
    assert_equal "Scrum team", label("project", "Scrum")
  end

  def test_scenario_a_project_with_a_method
    assert_equal :pm2, key("project", "PM²")
    assert_equal "Project · PM²", label("project", "PM²")
  end

  def test_scenario_an_unknown_value
    assert_equal :project, key("project", "Spotify model")
    assert_equal "Project · Spotify model", label("project", "Spotify model")
  end

  def test_scenario_no_attribute
    assert_equal %w[Portfolio Program Project], %w[portfolio program project].map { |type| label(type) }
  end

  def test_scenario_no_right_to_see_the_attribute
    # ways_of_working leaves out a project whose attributes the user may not see, so pick gets no value.
    assert_equal "Project", label("project", nil)
  end

  def test_scenario_switcher_button
    assert_equal :release_train, key("project", "SAFe")
    assert_equal "Release train", label("project", "SAFe")
  end
end
