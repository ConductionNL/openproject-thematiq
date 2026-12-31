# frozen_string_literal: true

require "open_project/thematiq/shell/core_guard"

module OpenProject
  module Thematiq
    # Pages Thematiq draws again in place of core's: Account settings, a project's Activity, a project's Members,
    # Notifications and the Administration overview (openspec/changes/page-takeovers).
    #
    # Each page prepends one action of one core controller, guarded by its own part in Shell::CoreGuard. Core's own
    # page renders when that part's files differ from the release the plugin was written against, when an
    # administrator switched the page off under "Pages drawn by Thematiq", when the request carries `classic=1`, or
    # when it is not for HTML. This file holds those decisions; it has no dependency on Rails.
    module Pages
      Page = Struct.new(:key, :controller, :action, :part, keyword_init: true)

      ALL = [
        Page.new(key: "account", controller: "MyController", action: :account, part: :page_account),
        Page.new(key: "activity", controller: "ActivitiesController", action: :index, part: :page_activity),
        Page.new(key: "members", controller: "MembersController", action: :index, part: :page_members),
        Page.new(key: "notifications", controller: "NotificationsController", action: :index, part: :page_notifications),
        Page.new(key: "admin_overview", controller: "AdminController", action: :index, part: :page_admin_overview)
      ].freeze

      KEYS = ALL.map(&:key).freeze

      def self.find(key)
        ALL.find { |page| page.key == key.to_s }
      end

      # The setting `page_takeovers`: the keys of the pages switched off, separated by commas. Nothing stored means
      # every page is on. Unknown keys are ignored.
      def self.switched_off(value)
        value.to_s.downcase.split(/[\s,|]+/) & KEYS
      end

      def self.on?(key, setting)
        KEYS.include?(key.to_s) && !switched_off(setting).include?(key.to_s)
      end

      # The pages whose guarded core files are unchanged. `changed` answers the changed files of a part, as
      # Shell::CoreGuard.changed_files does; the log line names them for every page left out.
      def self.installable(changed: ->(part) { Shell::CoreGuard.changed_files(part:) }, log: nil)
        ALL.select do |page|
          files = changed.call(page.part)
          next true if files.empty?

          log&.call("[openproject-thematiq] The page #{page.key} is core's again. These core files differ from " \
                    "OpenProject #{Shell::CoreGuard::CORE_VERSION}: #{files.join(', ')}.")
          false
        end
      end

      # Whether a request for an installed page renders core's own page instead of Thematiq's.
      def self.core_page?(key:, setting:, classic:, format:)
        return true unless on?(key, setting)
        return true if classic.to_s == "1"

        format.to_s != "html"
      end
    end
  end
end
