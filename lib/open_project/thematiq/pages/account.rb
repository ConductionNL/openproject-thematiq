# frozen_string_literal: true

module OpenProject
  module Thematiq
    module Pages
      # Account settings as the OpAccount board draws them: the profile, with the user attributes an administrator
      # mapped (Store#profile_attributes), and cards that summarise core's notification, appearance, security and
      # language settings and lead to core's pages, which keep them. Taken from Gina's
      # OpenProject::Planniq::AccountPage (openproject-portfoliq); the decisions here need no Rails.
      module Account
        # The rows of the Notifications card, in the board's order, read from core's global notification setting.
        ALERTS = {
          mentioned: ->(setting) { setting.mentioned },
          assigned: ->(setting) { setting.assignee },
          dates: ->(setting) { setting.due_date.present? || setting.start_date.present? },
          news: ->(setting) { setting.news_added },
          comments: ->(setting) { setting.work_package_commented }
        }.freeze

        # [[key, on], ...] for the card. A setting that cannot be read counts as off.
        def self.alerts(setting)
          ALERTS.map do |key, read|
            on = begin
              read.call(setting) ? true : false
            rescue StandardError
              false
            end
            [key, on]
          end
        end

        # [{ role:, id:, value: }] for the profile, in the order of the roles, only for mapped roles whose
        # attribute core still has. `values` answers an attribute's current value for the user.
        def self.fields(mapping, existing_ids, values)
          Store::PROFILE_ROLES.filter_map do |role|
            id = mapping[role]
            next unless id && existing_ids.include?(id)

            { role:, id:, value: values.call(id) }
          end
        end

        # Prepended to MyController with the takeover (Pages::DRAWERS). Draws the page; core's form action saves it.
        module Drawing
          private

          def thematiq_page_account
            store = OpenProject::Thematiq::Store.new
            # Core's custom_value_for takes the field itself and raises on an id.
            custom_fields = ::UserCustomField.where(id: store.profile_attributes.values).index_by(&:id)
            @thematiq_fields = Account.fields(store.profile_attributes, custom_fields.keys, lambda { |id|
              Account.value_text(@user.custom_value_for(custom_fields.fetch(id)))
            })
            setting = @user.notification_settings.find_by(project_id: nil) || ::NotificationSetting.new(user: @user)
            @thematiq_alerts = Account.alerts(setting)
            @thematiq_mail_editable = Account.mail_editable?(@user)
            render "thematiq/pages/account", layout: "no_menu"
          end
        end

        # The text of a user's value for the form: one value, the values of a multi-value field joined, or "".
        def self.value_text(custom_value)
          (custom_value.is_a?(Array) ? custom_value : [custom_value]).filter_map { |value| value.respond_to?(:value) ? value.value : nil }.join(", ")
        end

        # An e-mail address that comes from an identity provider cannot be changed here.
        def self.mail_editable?(user)
          !(user.respond_to?(:ldap_auth_source_id) && user.ldap_auth_source_id) &&
            !(user.respond_to?(:identity_url) && user.identity_url.to_s != "")
        end
      end
    end
  end
end
