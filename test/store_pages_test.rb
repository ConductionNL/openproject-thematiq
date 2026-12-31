# frozen_string_literal: true

require "test_helper"
require "yaml"

# The two settings of the pages Thematiq draws (#249): one switch per page, and the mapped profile attributes.
class StorePagesTest < Minitest::Test
  Store = OpenProject::Thematiq::Store
  Catalogue = OpenProject::Thematiq::Catalogue
  Pages = OpenProject::Thematiq::Pages

  def store(data = {})
    @backend = MemoryBackend.new(data)
    catalogue = Catalogue.from_document({ "version" => 1, "sets" => [{ "id" => "cunningham", "name" => "Cunningham", "tokens" => { "primary" => "#1a67a3" } }] })
    Store.new(backend: @backend, catalogue:)
  end

  def test_every_page_is_on_until_switched_off
    assert_equal Pages::KEYS, store.pages_on
  end

  def test_switching_notifications_off_stores_it_and_pages_reads_it
    s = store

    assert s.save_pages_on(%w[account activity members admin_overview bogus])
    assert_equal "notifications", @backend.data["page_takeovers"]
    assert_equal %w[account activity members admin_overview], s.pages_on
    assert Pages.core_page?(key: "notifications", setting: @backend.data["page_takeovers"], classic: nil, format: "html")
  end

  def test_all_pages_on_stores_nothing
    s = store("page_takeovers" => "members")

    assert s.save_pages_on(Pages::KEYS)
    assert_nil @backend.data["page_takeovers"]
  end

  # Scenario "No Organisation mapped" depends on this: an unmapped role is simply absent.
  def test_profile_attributes_map_existing_user_attributes_only
    s = store

    assert s.save_profile_attributes({ "job_title" => "12", "organisation" => "", "colour" => "4" }, [12, 13])
    assert_equal({ "job_title" => 12 }, s.profile_attributes)
    refute s.profile_attributes.key?("organisation")
  end

  def test_an_attribute_core_does_not_have_is_refused_and_nothing_is_stored
    s = store("profile_attributes" => { "location" => 13 })

    refute s.save_profile_attributes({ "job_title" => "99" }, [12, 13])
    refute s.save_profile_attributes({ "job_title" => "12; drop" }, [12, 13])
    assert_equal({ "location" => 13 }, s.profile_attributes)
  end

  def test_the_admin_page_offers_every_role_and_saves_against_core_attributes
    root = File.expand_path("..", __dir__)
    roles = YAML.load_file(File.join(root, "config/locales/en.yml")).dig("en", "thematiq", "pages", "profile", "roles")
    assert_equal Store::PROFILE_ROLES.sort, roles.keys.sort
    controller = File.read(File.join(root, "app/controllers/thematiq/admin_controller.rb"))
    assert_includes controller, "@store.save_profile_attributes(mapping, ::UserCustomField.pluck(:id))"
    assert_includes File.read(File.join(root, "app/views/thematiq/admin/show.html.erb")), 'name="profile_attributes[<%= role %>]"'
  end

  def test_a_broken_stored_mapping_reads_as_nothing
    assert_empty store("profile_attributes" => "job_title=12").profile_attributes
    assert_equal({ "skills" => 7 }, store("profile_attributes" => { "skills" => "7", "location" => "x" }).profile_attributes)
  end
end
