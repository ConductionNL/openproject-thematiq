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

      # The module that gives a page's controller its thematiq_page_<key>, prepended before the takeover.
      # A page without one stays core's.
      DRAWERS = { "account" => "OpenProject::Thematiq::Pages::Account::Drawing" }.freeze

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

      SETTING = "page_takeovers"

      # The stored switch setting, read from the plugin's settings when OpenProject runs.
      def self.setting
        settings = ::Setting.plugin_openproject_thematiq
        settings.respond_to?(:to_h) ? settings.to_h.transform_keys(&:to_s)[SETTING] : nil
      end

      # A module to prepend to the page's core controller. Its action draws the page with the controller's
      # `thematiq_page_<key>` method and calls core's action (super) when core's page applies, or when drawing
      # fails before anything was rendered. The controller must define that method; a page without one is not
      # installed (see install!).
      def self.takeover(page)
        key = page.key
        draw = :"thematiq_page_#{key}"
        Module.new do
          define_method(page.action) do |*args|
            if Pages.core_page?(key:, setting: Pages.setting, classic: params[:classic], format: request.format.symbol)
              return super(*args)
            end

            begin
              send(draw)
            rescue StandardError => e
              raise if performed?

              ::Rails.logger.error("[openproject-thematiq] The page #{key} fell back to core's: #{e.class}: #{e.message}") if defined?(::Rails)
              super(*args)
            end
          end
        end
      end

      # Prepends the takeover of every installable page whose controller can draw it. Called from Shell's
      # install step; `controllers` maps a page to its controller class, for tests.
      def self.install!(pages = installable, controllers: ->(page) { Object.const_get(page.controller) }, drawers: DRAWERS)
        pages.each_with_object([]) do |page, installed|
          controller = controllers.call(page)
          if (drawer = drawers[page.key]) && Object.const_defined?(drawer)
            mod = Object.const_get(drawer)
            controller.prepend(mod) unless controller.ancestors.include?(mod)
          end
          next unless controller.method_defined?(:"thematiq_page_#{page.key}") ||
                      controller.private_method_defined?(:"thematiq_page_#{page.key}")
          next if controller.ancestors.any? { |mod| mod.instance_variable_get(:@thematiq_page) == page.key }

          mod = takeover(page)
          mod.instance_variable_set(:@thematiq_page, page.key)
          controller.prepend(mod)
          installed << page.key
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
