# frozen_string_literal: true

require "test_helper"
require "yaml"

# What a repository gate reads: no scratch at the root, Dependabot with cooldowns, actions pinned by commit, and
# no wait for the network to go quiet in the end-to-end tests (ADR-146, decisions 13 and 16).
class RepositoryHygieneTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def test_the_root_holds_no_scratch
    %w[spike 13648file].each { |name| refute File.exist?(File.join(ROOT, name)), "#{name} is scratch and does not belong in the repository" }
    refute_includes File.read(File.join(ROOT, ".dockerignore")).lines.map(&:strip), "spike"
  end

  def test_dependabot_covers_ruby_javascript_and_actions_with_a_cooldown
    updates = YAML.load_file(File.join(ROOT, ".github/dependabot.yml")).fetch("updates")

    assert_equal %w[bundler github-actions npm], updates.map { |entry| entry["package-ecosystem"] }.sort
    updates.each { |entry| assert_equal 2, entry.dig("cooldown", "default-days"), entry["package-ecosystem"] }
    assert_equal "/test/e2e", updates.find { |entry| entry["package-ecosystem"] == "npm" }["directory"]
    assert File.exist?(File.join(ROOT, "test/e2e/package.json"))
  end

  def test_dependabot_does_not_hold_back_conduction_packages
    updates = YAML.load_file(File.join(ROOT, ".github/dependabot.yml")).fetch("updates")
    held = updates.reject { |entry| entry["package-ecosystem"] == "github-actions" }

    held.each { |entry| assert_operator entry.fetch("exclude-dependency-names").grep(/conduction/i).size, :>=, 1, entry["package-ecosystem"] }
  end

  def test_every_action_in_every_workflow_names_a_commit
    uses = Dir[File.join(ROOT, ".github/workflows/*.yml")].flat_map { |file| File.read(file).scan(/^\s*(?:-\s+)?uses:\s*(\S+)/).flatten }

    assert_operator uses.size, :>, 3
    uses.each { |use| assert_match(/@[0-9a-f]{40}\z/, use, "#{use} is not pinned by a commit SHA") }
  end

  def test_the_end_to_end_tests_do_not_wait_for_an_idle_network
    files = Dir[File.join(ROOT, "test/e2e/{specs,support}/**/*.js")]

    assert_operator files.size, :>, 1
    files.each { |file| refute_match(/networkidle/, File.read(file, encoding: "UTF-8"), file) }
  end
end
