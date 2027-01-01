# frozen_string_literal: true

require "test_helper"
require "yaml"
require "open_project/thematiq/pages"
require "open_project/thematiq/store"
require "open_project/thematiq/pages/account"

# The decisions of the Account settings page (#249).
class PagesAccountTest < Minitest::Test
  Account = OpenProject::Thematiq::Pages::Account

  Setting = Struct.new(:mentioned, :assignee, :due_date, :start_date, :news_added, :work_package_commented, keyword_init: true)
  Alert = Struct.new(:value) do
    def present? = !value.nil?
  end
  User = Struct.new(:ldap_auth_source_id, :identity_url)

  # Scenario "Notifications summary": mentions on and date alerts off.
  def test_scenario_notifications_summary
    setting = Setting.new(mentioned: true, assignee: false, due_date: Alert.new(nil), start_date: Alert.new(nil),
                          news_added: false, work_package_commented: false)

    alerts = Account.alerts(setting).to_h
    assert alerts[:mentioned]
    refute alerts[:dates]
    assert_equal %i[mentioned assigned dates news comments], Account.alerts(setting).map(&:first)
  end

  def test_a_date_alert_counts_as_on_and_an_unreadable_setting_as_off
    on = Setting.new(mentioned: false, assignee: true, due_date: Alert.new(1), start_date: Alert.new(nil))
    assert Account.alerts(on).to_h[:dates]
    refute Account.alerts(Object.new).to_h[:mentioned]
  end

  # Scenario "Saving the job title" reads its field from the mapping; an unmapped or deleted attribute is left out.
  def test_profile_fields_follow_the_mapping
    fields = Account.fields({ "job_title" => 12, "organisation" => 99 }, [12, 13], ->(id) { "Release train engineer" if id == 12 })

    assert_equal [{ role: "job_title", id: 12, value: "Release train engineer" }], fields
    assert_empty Account.fields({}, [12], ->(_id) { nil })
  end

  def test_a_value_reads_as_text_for_the_form
    value = Struct.new(:value)

    assert_equal "Release train engineer", Account.value_text(value.new("Release train engineer"))
    assert_equal "Kiel, Hamburg", Account.value_text([value.new("Kiel"), value.new("Hamburg")])
    assert_equal "", Account.value_text(nil)
  end

  # Core's custom_value_for raises on anything but a CustomField; a raise here makes the page fall back to core's.
  def test_the_drawer_hands_core_the_custom_field_not_its_id
    source = File.read(File.expand_path("../lib/open_project/thematiq/pages/account.rb", __dir__))

    assert_includes source, "@user.custom_value_for(custom_fields.fetch(id))"
    refute_match(/custom_value_for\(id\)/, source)
  end

  def test_the_drawer_is_registered_and_the_view_saves_through_core_form
    root = File.expand_path("..", __dir__)
    assert_equal "OpenProject::Thematiq::Pages::Account::Drawing", OpenProject::Thematiq::Pages::DRAWERS["account"]
    assert Account::Drawing.private_method_defined?(:thematiq_page_account)
    view = File.read(File.join(root, "app/views/thematiq/pages/account.html.erb"))
    assert_includes view, "url: my_account_path, method: :patch"
    assert_includes view, "my_notifications_path"
    names = YAML.load_file(File.join(root, "config/locales/en.yml")).dig("en", "thematiq", "pages", "account", "alerts")
    assert_equal Account::ALERTS.keys.map(&:to_s).sort, names.keys.sort
  end

  def test_an_identity_provider_address_is_read_only
    assert Account.mail_editable?(User.new(nil, nil))
    refute Account.mail_editable?(User.new(3, nil))
    refute Account.mail_editable?(User.new(nil, "oidc:keycloak"))
  end
end
