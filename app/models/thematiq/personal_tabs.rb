# frozen_string_literal: true

module Thematiq
  # The tabs one person pinned to the top bar, and the name they have in Nextcloud. See OpenProject::Thematiq::Shell::LaunchpadMenu.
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

    # nil when the row only holds a name.
    def keys_in_order = app_keys&.split(",")

    # The name for the bar: the one of Nextcloud when it sent one and Launchpad is the start page, else core's.
    # Only this person sees it. Everywhere else, and for everyone else, the name in OpenProject stays.
    def self.name_of(user)
      (row_of(user)&.display_name if OpenProject::Thematiq::Shell.launchpad_start?).presence || user.name
    end

    # Stores the name. An empty one removes it. updated_at stays: it says when the tabs changed.
    def self.rename(user, name)
      clean = OpenProject::Thematiq::Shell::LaunchpadMenu.clean_name(name)
      insert({ user_id: user.id }, unique_by: :user_id)
      where(user_id: user.id).update_all(display_name: clean)
    end

    # Stores what may be stored and returns it.
    def self.choose(user, keys)
      tabs = OpenProject::Thematiq::Shell::LaunchpadMenu.clean(keys)
      upsert({ user_id: user.id, app_keys: tabs.join(",") }, unique_by: :user_id)
      tabs
    end

    # Whether the migrations have run. Before it, everyone has the row of the administrator.
    def self.ready?
      connection.table_exists?(table_name) && column_names.include?("display_name")
    rescue ActiveRecord::ActiveRecordError
      false
    end
  end
end
