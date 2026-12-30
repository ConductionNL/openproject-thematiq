# frozen_string_literal: true

module Thematiq
  # The tabs one person pinned to the top bar. See OpenProject::Thematiq::Shell::LaunchpadMenu.
  #
  # A table of the plugin and not a key in core's user preferences: core refuses to save preferences with a key it does
  # not know, so a key left behind after removing the plugin would block a person's own settings page.
  class PersonalTabs < ApplicationRecord
    self.table_name = "thematiq_personal_tabs"

    belongs_to :user

    # The keys, in order, or nil when this person never changed them. An empty list is a choice: no tabs.
    def self.of(user)
      row_of(user)&.keys_in_order
    end

    def self.row_of(user)
      find_by(user_id: user.id) if user.logged? && ready?
    end

    def keys_in_order = app_keys.split(",")

    # Stores what may be stored and returns it.
    def self.choose(user, keys)
      tabs = OpenProject::Thematiq::Shell::LaunchpadMenu.clean(keys)
      upsert({ user_id: user.id, app_keys: tabs.join(",") }, unique_by: :user_id)
      tabs
    end

    # Whether the migration has run. Before it, everyone has the row of the administrator.
    def self.ready?
      connection.table_exists?(table_name)
    rescue ActiveRecord::ActiveRecordError
      false
    end
  end
end
