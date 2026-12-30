# frozen_string_literal: true

module OpenProject
  module Thematiq
    module Shell
      # The menu of Launchpad, for an OpenProject that people open from there: the same apps in the same order as the
      # apps menu of Thematiq for Nextcloud, with OpenProject among them as "Projects". Shell::AppSwitcher draws it.
      #
      # THIS LIST IS FIXED, like the one of NextcloudApps. It does not ask Nextcloud which apps are installed, nor in
      # which order a person put them in Nextcloud.
      module LaunchpadMenu
        # icon: path data. view: the viewBox, when it is not the 24 px grid. Filled icons, as Nextcloud draws its apps.
        Entry = Struct.new(:key, :path, :icon, :view, keyword_init: true) do
          def view_box = view || "0 0 24 24"

          # The name Nextcloud gives the app: its id in the address, and for OpenProject the app that links to it.
          def app = path ? path[%r{\A/apps/([a-z0-9_]+)}, 1] : "integration_openproject"
        end

        MATERIAL = "0 -960 960 960"

        ENTRIES = [
          Entry.new(key: :launchpad, path: "/apps/launchpad/",
                    icon: "M12 1.5 15.5 3.5v4L12 9.5 8.5 7.5v-4ZM5 5.5 8.5 7.5v4L5 13.5l-3.5-2v-4Zm14 0 3.5 2v4L19 13.5l-3.5-2v-4Z" \
                          "M12 9.5l3.5 2v4L12 17.5l-3.5-2v-4Zm-7 8 3.5 2v4L5 21.5l-3.5-2v-4Zm14 0 3.5 2v4L19 21.5l-3.5-2v-4Z"),
          # OpenProject itself: no path, its address is this OpenProject's list of projects.
          Entry.new(key: :projects, view: "0 0 150 150",
                    icon: "M80 110h.013a.874.874 0 0 0-.013.166c0 4.01 3.357 7.224 7.5 7.224s7.5-3.194 7.5-7.204c0-.082-.01-.186-.013-.186H95V92H80Z" \
                          "M115 13h-10C90.693 13 80 24.045 80 37.353V68H36C22.193 68 11 78.546 11 92.353v20C11 126.659 22.193 138 36 138h10" \
                          "c13.807 0 25-11.341 25-25.147v-20c0-.335-.012-.853-.025-.853H56v20.853C56 118.366 51.514 123 46 123H36" \
                          "c-5.514 0-10-4.634-10-10.147v-20C26 87.339 30.486 83 36 83h79c13.807 0 25-11.341 25-25.147v-20" \
                          "C140 24.045 128.807 13 115 13Zm10 44.853c0 5.514-4.486 10.147-10 10.147H95V37.353c0-5.515 4.486-9.853 10-9.853h10" \
                          "c5.514 0 10 4.338 10 9.853z"),
          Entry.new(key: :nextcloud_activity, path: "/apps/activity/", icon: "m8 22 1-7H4l9-13h2l-1 8h6L10 22H8Z"),
          Entry.new(key: :files, path: "/apps/files/",
                    icon: "M4 20q-.8 0-1.4-.6T2 18V6q0-.8.6-1.4T4 4h6l2 2h8q.8 0 1.4.6T22 8v10q0 .8-.6 1.4T20 20H4Z"),
          Entry.new(key: :office, path: "/apps/office/", view: MATERIAL,
                    icon: "M320-240h320v-80H320v80Zm0-160h320v-80H320v80ZM240-80q-33 0-56.5-23.5T160-160v-640q0-33 23.5-56.5T240-880h320" \
                          "l240 240v480q0 33-23.5 56.5T720-80H240Zm280-520h200L520-800v200Z"),
          Entry.new(key: :photos, path: "/apps/photos/",
                    icon: "M5 21c-.55 0-1.02-.2-1.41-.59A1.93 1.93 0 0 1 3 19V5c0-.55.2-1.02.59-1.41A1.93 1.93 0 0 1 5 3h14c.55 0 1.02.2 1.41.59" \
                          ".39.39.59.86.59 1.41v14a1.93 1.93 0 0 1-.59 1.41A1.93 1.93 0 0 1 19 21H5Zm1-4h12l-3.75-5-3 4L9 13l-3 4Z" \
                          "m2.5-7A1.5 1.5 0 1 0 8.5 7a1.5 1.5 0 0 0 0 3Z"),
          Entry.new(key: :teams, path: "/apps/circles/teams",
                    icon: "M12,5.5A3.5,3.5 0 0,1 15.5,9A3.5,3.5 0 0,1 12,12.5A3.5,3.5 0 0,1 8.5,9A3.5,3.5 0 0,1 12,5.5" \
                          "M5,8C5.56,8 6.08,8.15 6.53,8.42C6.38,9.85 6.8,11.27 7.66,12.38C7.16,13.34 6.16,14 5,14A3,3 0 0,1 2,11A3,3 0 0,1 5,8" \
                          "M19,8A3,3 0 0,1 22,11A3,3 0 0,1 19,14C17.84,14 16.84,13.34 16.34,12.38C17.2,11.27 17.62,9.85 17.47,8.42" \
                          "C17.92,8.15 18.44,8 19,8M5.5,18.25C5.5,16.18 8.41,14.5 12,14.5C15.59,14.5 18.5,16.18 18.5,18.25V20H5.5V18.25" \
                          "M0,20V18.5C0,17.11 1.89,15.94 4.45,15.6C3.86,16.28 3.5,17.22 3.5,18.25V20H0" \
                          "M24,20H20.5V18.25C20.5,17.22 20.14,16.28 19.55,15.6C22.11,15.94 24,17.11 24,18.5V20Z"),
          Entry.new(key: :mail, path: "/apps/mail/",
                    icon: "M20,8L12,13L4,8V6L12,11L20,6M20,4H4C2.89,4 2,4.89 2,6V18A2,2 0 0,0 4,20H20A2,2 0 0,0 22,18V6C22,4.89 21.1,4 20,4Z"),
          # From here on under "More".
          Entry.new(key: :register, path: "/apps/openregister/",
                    icon: "M12 3c4.4 0 8 1.8 8 4s-3.6 4-8 4-8-1.8-8-4 3.6-4 8-4M4 9c0 2.2 3.6 4 8 4s8-1.8 8-4v3c0 2.2-3.6 4-8 4s-8-1.8-8-4V9" \
                          "M4 14c0 2.2 3.6 4 8 4s8-1.8 8-4v3c0 2.2-3.6 4-8 4s-8-1.8-8-4v-3Z"),
          Entry.new(key: :dossiq, path: "/apps/dossiq/",
                    icon: "M5 3h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2m0 2v4h14V5H5m0 6v8h4v-8H5m6 0v8h8v-8h-8"),
          Entry.new(key: :pipelinq, path: "/apps/pipelinq/",
                    icon: "M9 4a3.5 3.5 0 1 0 0 7 3.500 3.500 0 0 0 0-7ZM2 20v-2.500C2 15 6 13 9 13s7 2 7 4.500V20Z" \
                          "M18 5h4v2h-4ZM18 10h4v2h-4ZM18 15h3v2h-3Z"),
          Entry.new(key: :talk, path: "/apps/spreed/",
                    icon: "M12 2a10 10 0 1 0 5.2 18.5c1.2.5 3.9 1.9 4.6 1.3.7-.7-.8-3.7-1.2-4.9A10 10 0 0 0 12 2Z" \
                          "m0 3.8a6.2 6.2 0 1 1 0 12.4 6.2 6.2 0 0 1 0-12.4Z"),
          Entry.new(key: :calendar, path: "/apps/calendar/",
                    icon: "M19 4h-1V2h-2v2H8V2H6v2H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6a2 2 0 0 0-2-2m0 16H5V10h14v10Z"),
          Entry.new(key: :contacts, path: "/apps/contacts/",
                    icon: "M16 17v2H2v-2s0-4 7-4 7 4 7 4m-3.5-9.5A3.5 3.5 0 1 0 9 11a3.5 3.5 0 0 0 3.5-3.5m3.4 5.5A5.3 5.3 0 0 1 18 17v2h4v-2" \
                          "s0-3.6-6.100-4M15 4a3.400 3.400 0 0 0-1.900.600 5 5 0 0 1 0 5.800A3.400 3.400 0 0 0 15 11a3.500 3.500 0 0 0 0-7Z"),
          Entry.new(key: :tasks, path: "/apps/tasks/", icon: "M9 20.4 2 13.400l1.750-1.750L9 16.900 20.250 5.650 22 7.400 9 20.400Z")
        ].freeze

        # How many show before "More", for the apps and for the create actions.
        FIRST_APPS = 8
        FIRST_ACTIONS = 3

        # The tabs in the bar when the administrator picked none.
        DEFAULT_TABS = %w[launchpad files mail calendar projects].freeze

        # The most tabs in the bar, the same as the most pins in Thematiq for Nextcloud.
        MAX_TABS = 6

        TABS_SCRIPT_PATH = File.expand_path("assets/launchpad_tabs.js", __dir__)

        def self.keys = ENTRIES.map { |entry| entry.key.to_s }

        # A name as one line of at most 255 characters, or nil without one.
        def self.clean_name(name)
          line = name.to_s.scrub("").gsub(/[[:cntrl:]]+/, " ").gsub(/[[:space:]]+/, " ").strip[0, 255]
          line unless line.nil? || line.empty?
        end

        # What may be a tab: an app of the menu, each once, at most MAX_TABS.
        def self.clean(wanted)
          (Array(wanted).grep(String) & keys).first(MAX_TABS)
        end

        # Between the names of this menu and the ones of Nextcloud. A name the other side does not have is left out.
        def self.to_apps(wanted) = wanted.filter_map { |key| fetch(key)&.app }

        def self.from_apps(apps)
          Array(apps).filter_map { |app| ENTRIES.find { |entry| entry.app == app }&.key&.to_s }
        end

        # The tabs of a person: their own when they changed them, OpenProject left out if they took it off. Else the
        # administrator's row, where OpenProject always has a place.
        def self.tabs(own, row)
          return clean(own) if own

          AppRow.pick(clean(row), keys, "projects")
        end

        # Dragging apps on and off the bar.
        def self.tabs_script
          @tabs_script ||= File.read(TABS_SCRIPT_PATH)
        end

        def self.fetch(key)
          ENTRIES.find { |entry| entry.key.to_s == key.to_s }
        end
      end
    end
  end
end
