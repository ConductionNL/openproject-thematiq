# frozen_string_literal: true

require "open_project/thematiq/shell/core_guard"

module OpenProject
  module Thematiq
    # The shared top bar and the project menu. See docs/shell-structure.md for what each part uses and why.
    #
    #   Shell::CoreGuard      the core files the shell depends on, with their checksums
    #   Shell::CreateDialog   every create action of a project opens core's create dialog
    #   Shell::CreateDialogFields  the board's fields in that dialog: parent, assignee, priority and dates
    #   Shell::TopBar         two small overrides of OpenProject's top menu helpers
    #   Shell::ProjectMenu    the overrides of the project menu helpers and the project switcher
    #   Shell::ProjectKind    the icon and label for the kind of a project, before its name
    #   Shell::Home           Home and My page as one page
    #   Shell::NextcloudApps  the Nextcloud column of the app switcher
    #   Shell::AppRow         which apps and modules the top bar shows as icons
    #   Shell::AppSwitcher    the list under the nine-dot button, in place of core's
    #   Shell::AccountMenu    the account menu as a dropdown under the avatar, in place of core's sheet
    #   Shell::Logo           the logo of the active design system, as a CSS rule
    #   Shell::Gantt          the Gantt page as the OpGantt board draws it: a script and a stylesheet on core's chart
    #   Shell::SignIn         the sign-in page as Nextcloud draws it, from two hooks and a stylesheet
    #
    # The view hooks are registered in OpenProject::Thematiq::Hooks.
    module Shell
      # The plugin setting that holds the Nextcloud address for the app switcher links.
      # It is one optional key in Setting.plugin_openproject_thematiq.
      NEXTCLOUD_URL_SETTING = "nextcloud_url"

      # The Nextcloud address for the app switcher links, or nil. When it is nil the app switcher
      # shows OpenProject's own modules and no Nextcloud column.
      def self.nextcloud_url
        settings = Setting.plugin_openproject_thematiq
        value = settings.respond_to?(:to_h) ? settings.to_h.stringify_keys[NEXTCLOUD_URL_SETTING] : nil
        NextcloudApps.normalize(value)
      end

      # The plugin setting for an OpenProject that people open from Launchpad, the start page in Nextcloud:
      # true or absent. It only counts with a Nextcloud address, because without one there is no way to Launchpad.
      LAUNCHPAD_START_SETTING = "launchpad_start"

      def self.launchpad_start?
        settings = Setting.plugin_openproject_thematiq
        settings.respond_to?(:to_h) && settings.to_h.stringify_keys[LAUNCHPAD_START_SETTING] == true && !nextcloud_url.nil?
      end

      # The plugin setting that says which apps and modules show as icons in the top bar, in order:
      # "files, mail, calendar, work_packages, boards, gantt, meetings". It is one optional key in
      # Setting.plugin_openproject_thematiq. Empty gives the row of the design, "none" gives no row.
      TOP_BAR_APPS_SETTING = "top_bar_apps"

      # The wanted keys, see Shell::AppRow. With Launchpad as the start page they are its tabs, and empty gives the
      # usual ones.
      def self.top_bar_apps
        settings = Setting.plugin_openproject_thematiq
        value = settings.respond_to?(:to_h) ? settings.to_h.stringify_keys[TOP_BAR_APPS_SETTING] : nil
        return LaunchpadMenu::DEFAULT_TABS if value.to_s.strip.empty? && launchpad_start?

        AppRow.wanted(value)
      end

      # Called from the engine's to_prepare block.
      #
      # The hooks only add markup, so they always run. The helper overrides lean on
      # private core methods, so they are only installed when the core files are the ones
      # they were written against. On any other OpenProject version the core top bar renders
      # unchanged and the log names the files that moved.
      def self.install!
        require "open_project/thematiq/shell/create_dialog"
        require "open_project/thematiq/shell/create_dialog_fields"
        require "open_project/thematiq/shell/nextcloud_apps"
        require "open_project/thematiq/shell/launchpad_menu"
        require "open_project/thematiq/shell/app_row"
        require "open_project/thematiq/shell/logo"
        require "open_project/thematiq/shell/sign_in"
        require "open_project/thematiq/shell/top_bar"
        require "open_project/thematiq/shell/app_switcher"
        require "open_project/thematiq/shell/account_menu"

        require "open_project/thematiq/shell/project_kind"
        require "open_project/thematiq/shell/project_menu"

        require "open_project/thematiq/shell/home"
        require "open_project/thematiq/shell/gantt"

        { top_bar: [TopBar, AppSwitcher, AccountMenu], project_menu: [ProjectMenu], project_kinds: [ProjectKind], home: [Home],
          create_dialog: [CreateDialogFields] }.each do |part, overrides|
          changed = CoreGuard.changed_files(part:)
          next overrides.each(&:install!) if changed.empty?

          Rails.logger.error(
            "[openproject-thematiq] The #{part.to_s.tr('_', ' ')} overrides are off. These core files differ from " \
            "OpenProject #{CoreGuard::CORE_VERSION}: #{changed.join(', ')}. " \
            "See docs/shell-structure.md, \"When an OpenProject upgrade breaks this\"."
          )
        end
      end
    end
  end
end
