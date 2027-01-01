# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "fileutils"
require "yaml"
require "open_project/thematiq/pages"

# Every page Thematiq draws again falls back to core's (#249, openspec/changes/page-takeovers).
class PagesTest < Minitest::Test
  Pages = OpenProject::Thematiq::Pages
  Guard = OpenProject::Thematiq::Shell::CoreGuard

  def test_five_pages_each_on_one_core_action
    assert_equal %w[account activity members notifications admin_overview], Pages::KEYS
    actions = Pages::ALL.map { |page| [page.controller, page.action] }
    assert_equal actions.uniq, actions, "no core action is taken over twice"
  end

  def test_every_page_has_its_own_guard_part_with_a_controller_and_a_view
    Pages::ALL.each do |page|
      files = Guard::PARTS.fetch(page.part)
      assert_equal 2, files.size, page.key
      assert(files.any? { |file| file.start_with?("app/controllers/") }, page.key)
      assert(files.any? { |file| file.start_with?("app/views/") }, page.key)
      files.each { |file| assert_match(/\A\h{64}\z/, Guard::FILES.fetch(file), file) }
    end
    assert_includes Guard::PARTS.fetch(:page_members), "app/controllers/members_controller.rb"
  end

  # Scenario "A changed core file": members_controller.rb no longer matches, so Members is core's and the log
  # names the file. The other pages stay drawn.
  def test_scenario_a_changed_core_file
    logged = []
    changed = ->(part) { part == :page_members ? ["app/controllers/members_controller.rb"] : [] }

    installed = Pages.installable(changed:, log: ->(line) { logged << line })

    refute_includes installed.map(&:key), "members"
    assert_equal %w[account activity notifications admin_overview], installed.map(&:key)
    assert_equal 1, logged.size
    assert_includes logged.first, "app/controllers/members_controller.rb"
  end

  def test_a_changed_checksum_installs_nothing_on_disk
    Dir.mktmpdir do |core|
      FileUtils.mkdir_p(File.join(core, "app/controllers"))
      FileUtils.mkdir_p(File.join(core, "app/views/members"))
      File.write(File.join(core, "app/controllers/members_controller.rb"), "class MembersController; end\n")
      File.write(File.join(core, "app/views/members/index.html.erb"), "<p></p>\n")

      changed = ->(part) { Guard.changed_files(core, part:) }
      assert_empty Pages.installable(changed:), "no page installs against unknown core files"
    end
  end

  # Scenario "Switched off": Notifications switched off renders core's notification centre.
  def test_scenario_switched_off
    assert Pages.core_page?(key: "notifications", setting: "notifications", classic: nil, format: "html")
    refute Pages.core_page?(key: "members", setting: "notifications", classic: nil, format: "html")
  end

  def test_nothing_stored_means_every_page_is_drawn
    Pages::KEYS.each { |key| refute Pages.core_page?(key:, setting: nil, classic: nil, format: "html"), key }
  end

  def test_classic_and_non_html_requests_get_core_page
    assert Pages.core_page?(key: "account", setting: "", classic: "1", format: "html")
    assert Pages.core_page?(key: "account", setting: "", classic: nil, format: "json")
    assert Pages.core_page?(key: "account", setting: "", classic: nil, format: "turbo_stream")
  end

  Request = Struct.new(:format)
  Format = Struct.new(:symbol)

  # Stands in for a core controller: its action is core's page.
  class FakeController
    attr_accessor :params, :request, :drawn

    def initialize(classic: nil, format: :html, fail: false)
      @params = { classic: }
      @request = Request.new(Format.new(format))
      @fail = fail
      @performed = false
    end

    def account = :core

    def performed? = @performed

    private

    def thematiq_page_account
      raise "no profile fields" if @fail

      @performed = true
      :thematiq
    end
  end

  class PlainController
    def index = :core
  end

  def installed_fake
    klass = Class.new(FakeController)
    assert_equal ["account"], Pages.install!([Pages.find("account")], controllers: ->(_page) { klass }, drawers: {})
    klass
  end

  # Pages.setting answers `value` inside the block. OpenProject's minitest ships without minitest/mock.
  def with_setting(value)
    original = Pages.method(:setting)
    Pages.define_singleton_method(:setting) { value }
    yield
  ensure
    Pages.define_singleton_method(:setting, original)
  end

  def test_an_installed_page_draws_thematiq_and_yields_to_core_when_it_should
    klass = installed_fake
    with_setting(nil) do
      assert_equal :thematiq, klass.new.account
      assert_equal :core, klass.new(classic: "1").account
      assert_equal :core, klass.new(format: :json).account
      assert_equal :core, klass.new(fail: true).account, "a failure before rendering falls back to core's page"
    end
    with_setting("account") { assert_equal :core, klass.new.account }
  end

  def test_install_is_idempotent_and_skips_a_controller_that_cannot_draw_the_page
    klass = installed_fake
    assert_empty Pages.install!([Pages.find("account")], controllers: ->(_page) { klass }, drawers: {})
    assert_empty Pages.install!([Pages.find("activity")], controllers: ->(_page) { PlainController }, drawers: {})
    refute(PlainController.ancestors.any? { |mod| mod.instance_variable_get(:@thematiq_page) })
  end

  ROOT = File.expand_path("..", __dir__)

  def test_the_admin_page_offers_one_switch_per_page_with_a_name
    names = YAML.load_file(File.join(ROOT, "config/locales/en.yml")).dig("en", "thematiq", "pages", "settings", "names")
    assert_equal Pages::KEYS.sort, names.keys.sort
    view = File.read(File.join(ROOT, "app/views/thematiq/admin/show.html.erb"))
    assert_includes view, 'name="pages[]"'
    assert_includes File.read(File.join(ROOT, "config/routes.rb")), "thematiq/admin#update_pages"
    assert_includes File.read(File.join(ROOT, "app/controllers/thematiq/admin_controller.rb")), "@store.save_pages_on("
  end

  def test_the_switch_setting_ignores_unknown_keys_and_case
    assert_equal %w[members activity], Pages.switched_off(" Members, activity|home ")
    assert Pages.core_page?(key: "unknown", setting: "", classic: nil, format: "html")
  end
end
