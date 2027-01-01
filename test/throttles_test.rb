# frozen_string_literal: true

require "test_helper"
require "open_project/thematiq/throttles"

# The rules are registered on Rack::Attack, which these tests do not load: a recorder stands in for it, and the
# counting the real class does is replayed over the block each rule gives.
class ThrottlesTest < Minitest::Test
  Throttles = OpenProject::Thematiq::Throttles
  Request = Struct.new(:ip, :path)

  # Records each throttle and, like Rack::Attack, counts a source per rule in one period and refuses above the limit.
  class Recorder
    attr_reader :rules

    def initialize
      @rules = {}
      @counts = Hash.new(0)
    end

    def throttle(name, limit:, period:, &block)
      @rules[name] = { limit:, period:, block: }
    end

    # true when this request would answer 429
    def refused?(request)
      @rules.any? do |name, rule|
        key = rule[:block].call(request)
        next false unless key

        @counts[[name, key]] += 1
        @counts[[name, key]] > rule[:limit]
      end
    end
  end

  def registered
    Recorder.new.tap { |recorder| Throttles.register(recorder) }
  end

  def test_both_token_endpoints_get_a_rule_of_a_minute
    recorder = Recorder.new

    assert_equal %w[thematiq/setup thematiq/metrics], Throttles.register(recorder)
    assert_equal [60, 60], recorder.rules.values.map { |rule| rule[:period] }
  end

  def test_the_next_request_after_the_limit_is_refused_for_the_setup_endpoint
    recorder = registered
    request = Request.new("203.0.113.7", "/thematiq/api/v1/setup")

    20.times { refute recorder.refused?(request) }
    assert recorder.refused?(request), "the 21st request of the minute must be refused"
  end

  def test_the_next_request_after_the_limit_is_refused_for_the_metrics_endpoint
    recorder = registered
    request = Request.new("203.0.113.7", "/thematiq/metrics")

    30.times { refute recorder.refused?(request) }
    assert recorder.refused?(request)
  end

  def test_another_source_and_another_address_are_not_counted
    recorder = registered
    abuser = Request.new("203.0.113.7", "/thematiq/api/v1/setup")
    21.times { recorder.refused?(abuser) }

    refute recorder.refused?(Request.new("198.51.100.9", "/thematiq/api/v1/setup"))
    refute recorder.refused?(Request.new("203.0.113.7", "/thematiq/api/v1/shell-tokens"))
    assert_nil Throttles.source(Throttles::RULES.first, Request.new("203.0.113.7", "/projects"))
  end

  def test_a_relative_url_root_does_not_hide_the_address
    rule = Throttles::RULES.last

    assert_equal "203.0.113.7", Throttles.source(rule, Request.new("203.0.113.7", "/openproject/thematiq/metrics"))
  end

  def test_the_rules_watch_the_addresses_the_routes_serve
    routes = File.read(File.expand_path("../config/routes.rb", __dir__))

    Throttles::RULES.each { |rule| assert_includes routes, %("#{rule[:path].delete_prefix('/')}"), rule[:name] }
  end

  def test_the_engine_registers_the_rules_only_when_rack_attack_is_there
    engine = File.read(File.expand_path("../lib/open_project/thematiq/engine.rb", __dir__))

    assert_match(/initializer "openproject_thematiq\.throttles" do\s+next unless defined\?\(::Rack::Attack\)/, engine)
    assert_includes engine, "Throttles.register(::Rack::Attack)"
  end
end

# The public surface names its reason, and a GET that changes state says why. These are read from the source,
# as the other tests here do, because the controllers need OpenProject to load.
class ControllerPostureTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  BARE = %w[files shell_tokens setup_endpoint metrics].freeze

  def source(name)
    File.read(File.join(ROOT, "app/controllers/thematiq/#{name}_controller.rb"))
  end

  def test_every_bare_controller_carries_a_public_endpoint_reason
    BARE.each do |name|
      assert_match(/^  # public-endpoint: \S.+\n  class \w+Controller < ActionController::Metal/, source(name), name)
    end
  end

  def test_every_bare_controller_in_the_plugin_is_one_of_the_four
    bare = Dir[File.join(ROOT, "app/controllers/thematiq/*_controller.rb")].select { |file| File.read(file).include?("< ActionController::Metal") }

    assert_equal BARE.sort, bare.map { |file| File.basename(file, "_controller.rb") }.sort
  end

  def test_the_appearance_link_says_why_a_get_changes_state
    assert_match(/# state-changing-get: \S.+\n(?:    #.*\n)*    def show/, source("appearance"))
  end

  def test_the_upload_redirect_helper_is_private
    admin = source("admin")

    assert_operator admin.index("def redirect_after_files"), :>, admin.index("\n    private\n")
  end
end
