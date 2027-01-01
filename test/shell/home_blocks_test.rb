# frozen_string_literal: true

require "test_helper"
require "logger"
require "stringio"
require "open_project/thematiq/shell/home"

# The blocks another plugin adds to the merged Home (openproject-portfoliq: due this week, my projects, my time).
class HomeBlocksTest < Minitest::Test
  Home = OpenProject::Thematiq::Shell::Home
  User = Struct.new(:logged) do
    def logged? = logged
  end
  Component = Class.new
  Failing = Class.new { def initialize = raise("boom") }

  # Stands in for the view: renders a component by the name of its class.
  class View
    def render(component) = "<#{component.class.name}>"
  end

  def setup = Home.reset_blocks!
  def teardown = Home.reset_blocks!

  def test_a_registered_block_shows_for_a_signed_in_user_in_registration_order
    Home.register_block("due_this_week", Component, title: "Due this week")
    Home.register_block("my_time", Component, title: "My time")

    assert_equal %w[due_this_week my_time], Home.blocks_for(User.new(true)).map(&:key)
    assert_equal ["Due this week", "My time"], Home.blocks_for(User.new(true)).map(&:title)
    assert_equal [:after_grid], Home.blocks_for(User.new(true)).map(&:position).uniq
  end

  def test_a_block_that_fails_is_left_out_with_one_line_in_the_log
    out = StringIO.new
    logger = Logger.new(out)
    Home.register_block("broken", Failing)
    block = Home.blocks_for(User.new(true)).first

    assert_nil Home.render_block(block, View.new, logger:)
    assert_equal 1, out.string.lines.size
    assert_includes out.string, "home block broken failed: RuntimeError: boom"
  end

  def test_a_working_block_renders_through_the_view
    Home.register_block("fine", Component)

    assert_equal "<HomeBlocksTest::Component>", Home.render_block(Home.blocks_for(User.new(true)).first, View.new, logger: Logger.new(StringIO.new))
  end

  def test_an_anonymous_visitor_gets_no_block
    Home.register_block("due_this_week", Component)

    assert_empty Home.blocks_for(User.new(false))
    assert_empty Home.blocks_for(nil)
  end

  def test_without_a_registered_block_nothing_is_added
    assert_empty Home.blocks_for(User.new(true))
  end

  def test_registering_a_key_again_replaces_it_in_place
    Home.register_block("a", Component, title: "First")
    Home.register_block("b", Component)
    Home.register_block("a", Component, title: "Second")

    assert_equal %w[a b], Home.blocks_for(User.new(true)).map(&:key)
    assert_equal "Second", Home.blocks_for(User.new(true)).first.title
  end

  def test_a_block_without_a_key_a_class_or_a_known_position_is_refused
    assert_raises(ArgumentError) { Home.register_block(" ", Component) }
    assert_raises(ArgumentError) { Home.register_block("x", "not a class") }
    assert_raises(ArgumentError) { Home.register_block("x", Component, position: :top) }
  end

  def test_the_view_renders_the_blocks_after_the_grid_and_before_the_more_section
    view = File.read(File.expand_path("../../app/views/thematiq/shell/home.html.erb", __dir__))

    assert_operator view.index("opce-my-page"), :<, view.index("Home.blocks_for(User.current)")
    assert_operator view.index("Home.blocks_for(User.current)"), :<, view.index("thematiq-home--more")
  end
end
