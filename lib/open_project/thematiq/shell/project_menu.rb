# frozen_string_literal: true

module OpenProject
  module Thematiq
    module Shell
      # The project menu from the OpNav design, on OpenProject's own menu.
      #
      # OpenProject builds the menu in helper methods and the project switcher in a view component,
      # so no view override and no hook reaches them. Every override here calls super and adds to
      # what core returns. Which items a user sees stays core's decision: the items still come from
      # OpenProject's menu and permission helpers.
      #
      # Written against OpenProject 17.9.1:
      #   lib/redmine/menu_manager/menu_helper.rb               (render_menu, render_menu_node,
      #                                                          render_menu_toggler, badge_for)
      #   app/components/header/project_select_component.rb     (trigger_label)
      #   app/components/header/projects/node_component.rb     (a row of the switcher's list)
      #   app/views/header/projects/index.html.erb             (the list, one node after the other)
      # CoreGuard holds their checksums. Shell.install! skips this module when they differ.
      #
      # The menu has one level, in a project and outside one. Core still renders the submenu of a module inside
      # its li; stylesheets/shell/30-fixed-menu.css hides it, and the script below shows its links as pills on
      # the page of the module. Collapsed, the menu is a rail of icons (stylesheets/shell/35-menu-rail.css): the
      # state, the button and where it is kept are core's.
      module ProjectMenu
        # Which title an item goes under. This only decides where a title is drawn.
        # An item that is not listed stays in the group of the item before it.
        GROUPS = {
          plan: %w[overview activity roadmap work_packages gantt calendar_view team_planner_view boards backlogs
                   resource_management],
          together: %w[meetings wiki news forums costs budgets documents repository]
        }.freeze

        # These sit at the foot of the menu, under a spacer and without a title.
        BOTTOM = %w[members settings].freeze

        # The script that shows the views of the open module as pills on its page.
        # It is inlined at the end of the page, because the official image serves no plugin assets.
        SCRIPT_PATH = File.expand_path("assets/project_menu.js", __dir__)

        def self.script
          @script ||= File.read(SCRIPT_PATH)
        end

        # OpenProject's introduction tour without the steps that point at core's return arrow, which the
        # project menu hides. See assets/tour.js.
        TOUR_SCRIPT_PATH = File.expand_path("assets/tour.js", __dir__)

        def self.tour_script
          @tour_script ||= File.read(TOUR_SCRIPT_PATH)
        end

        def self.install!
          helper = ::Redmine::MenuManager::MenuHelper
          helper.prepend(Helper) unless helper.ancestors.include?(Helper)

          component = ::Header::ProjectSelectComponent
          component.prepend(Switcher) unless component.ancestors.include?(Switcher)

          node = ::Header::Projects::NodeComponent
          node.prepend(AllProjects) unless node.ancestors.include?(AllProjects)
        end

        # :plan, :together, :bottom or nil. Wiki items are named after their page, "wiki-<slug>".
        def self.group_for(name)
          name = name.to_s
          return :bottom if BOTTOM.include?(name)

          name = "wiki" if name.start_with?("wiki-")
          GROUPS.find { |_, names| names.include?(name) }&.first
        end

        module Helper
          # Core renders the list. This starts a fresh record of the titles drawn in it, and marks the list as
          # fixed: stylesheets/shell/30-fixed-menu.css only applies to a list with that class.
          #
          # Notifications has no menu of its own kind: core fills the sidebar with its filters. Those go into a hidden
          # block the script reads, and the global menu stays where it is on every other page.
          def render_menu(menu, project = nil)
            filters = super if menu == :notifications_menu
            menu = :global_menu if filters
            @thematiq_nav_drawn = []
            list = super(menu, project)&.sub('class="menu_root ', 'class="menu_root thematiq-nav-fixed ')&.html_safe # rubocop:disable Rails/OutputSafety
            filters ? safe_join([list, tag.div(filters, class: "thematiq-nav-source", hidden: true)].compact) : list
          end

          # A group title, or the spacer above the bottom items, before the first item that needs one.
          def render_menu_node(node, project = nil)
            html = super
            return html unless @menu == :project_menu && html.present? && node.parent&.name == :root

            lead = thematiq_nav_lead(node)
            lead ? safe_join([lead, html], "\n") : html
          end

          private

          # No arrow: the menu has one level. The views of a module show on its page, see assets/project_menu.js.
          def render_menu_toggler(_node)
            "".html_safe
          end

          # The number of open work packages the user may see in this project, on the menu item.
          def badge_for(item)
            core = super
            return core unless @menu == :project_menu && item.name == :work_packages && @project&.persisted?

            count = WorkPackage.visible(User.current).where(project_id: @project.id).with_status_open.count
            return core if count.zero?

            safe_join([core, thematiq_nav_count(count)].compact)
          end

          def thematiq_nav_count(count)
            tag.span(class: "thematiq-nav-count") do
              concat number_with_delimiter(count)
              concat tag.span(" #{t('thematiq.shell.project_menu.open')}", class: "sr-only")
            end
          end

          def thematiq_nav_lead(node)
            group = ProjectMenu.group_for(node.name)
            return if group.nil? || @thematiq_nav_drawn.include?(group)

            @thematiq_nav_drawn << group
            if group == :bottom
              tag.li(nil, class: "thematiq-nav-spacer", role: "presentation", aria: { hidden: true })
            else
              tag.li(t("thematiq.shell.project_menu.groups.#{group}"), class: "thematiq-nav-group")
            end
          end
        end

        # "All projects" as the first row of the switcher's list. It leads where core's "leave project" button leads: the
        # same module for all projects, with the global menu, or Home for a module that has no such page.
        # A search is for a project by name, so the row steps aside then.
        module AllProjects
          def before_render
            super
            return if @query_terms.any? || !@component.is_a?(Primer::Alpha::TreeView)
            return if ::RequestStore.store[:thematiq_all_projects]

            ::RequestStore.store[:thematiq_all_projects] = true
            @component.with_leaf(label: thematiq_all_projects_label, select_variant: :none, current: @current_project_id.nil?,
                                 href: helpers.home_path(jump: @jump.presence || "projects"),
                                 data: { test_selector: "thematiq-all-projects" })
          end

          private

          def thematiq_all_projects_label
            text = helpers.tag.span(I18n.t("header.project_select_component.all_projects"), class: "thematiq-kind-row__text")
            helpers.tag.span(helpers.safe_join([ProjectKind.tile(:all), text]), class: "thematiq-kind-row")
          end
        end

        # The project switcher button: the icon of the kind of project, the kind and the name.
        module Switcher
          def trigger_label
            kind = ProjectKind.for(@current_project) if @current_project
            name = helpers.tag.strong(super, class: "thematiq-project--name")
            label = helpers.tag.span(kind.label, class: "thematiq-project--label") if kind

            helpers.safe_join(
              [
                ProjectKind.tile(kind ? kind.key : :all),
                helpers.tag.span(helpers.safe_join([label, name].compact), class: "thematiq-project--text")
              ]
            )
          end
        end
      end
    end
  end
end
