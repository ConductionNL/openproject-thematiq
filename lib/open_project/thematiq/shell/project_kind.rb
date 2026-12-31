# frozen_string_literal: true

require "erb"

module OpenProject
  module Thematiq
    module Shell
      # The kind of a project, as an icon before its name and as text: scrum team, kanban team, release train,
      # program, portfolio, or a project with its method (waterfall, PM², PRINCE2).
      #
      # OpenProject itself knows three kinds, in Project#workspace_type: project, program and portfolio. How a
      # project works is not something core records, so it comes from a project attribute an administrator makes:
      # a list named "Way of working". Without that attribute, or without a value, a project shows as a project.
      # The plugin never creates or changes the attribute, and guesses nothing from modules or names.
      #
      # The value follows core's rights: someone who may not see the attribute of a project gets core's kind.
      #
      # Overrides, written against OpenProject 17.9.1 and guarded by the part project_kinds of CoreGuard:
      #   app/helpers/header/projects_helper.rb       (project_node_label, show_workspace_type_badge?)
      #   app/components/projects/row_component.rb    (name_link_section, column_value)
      #   app/helpers/sort_helper.rb                  (find_filter_for_column)
      # Shell::ProjectMenu::Switcher shows the same icon on the button of the project switcher.
      module ProjectKind
        ATTRIBUTE = "Way of working"

        # The key of the column in the projects table, see project_kind_column.rb.
        COLUMN = :thematiq_kind

        # Drawn on a 24 px grid in the colour of the text. The tone picks the tile's colours, see
        # stylesheets/shell/25-project-kind.css.
        ICONS = {
          portfolio: [:done, "M4 7h16v13H4zM8 7V4h8v3M4 13h16"],
          program: [:done, "M12 3l9 5-9 5-9-5zM3 12l9 5 9-5M3 16l9 5 9-5"],
          release_train: [:done, "M6 3h12a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM4 11h16M12 3v8M8 14h.01M16 14h.01M8 17l-2 4M16 17l2 4"],
          scrum: [:success, "M20 11a8 8 0 0 0-14.3-4L3 10M3 5v5h5M4 13a8 8 0 0 0 14.3 4l2.7-3M21 19v-5h-5"],
          kanban: [:success, "M4 4h4v16H4zM10 4h4v9h-4zM16 4h4v12h-4z"],
          waterfall: [:attention, "M3 5h6v7h6v7h6"],
          prince2: [:attention, "M5 21V4h14l-4 5 4 5H5"],
          pm2: [:accent, "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM15.5 8.5l-2 5-5 2 2-5z"],
          pm2_agile: [:accent, "M6 16a3 3 0 1 0 0 6 3 3 0 0 0 0-6zM18 2a3 3 0 1 0 0 6 3 3 0 0 0 0-6zM9 19h4a3 3 0 0 0 3-3v-1a3 3 0 0 1 2-3V8"],
          task_list: [:neutral, "M3 6l1.5 1.5L7 5M3 12l1.5 1.5L7 11M3 18l1.5 1.5L7 17M11 6h10M11 12h10M11 18h10"],
          project: [:neutral, "M4 4h16v16H4zM8 8v8M12 8v5M16 8v3"],
          all: [:neutral, "M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z"]
        }.freeze

        # The value of the attribute, folded, to a kind. Any other value keeps the kind of core and shows as text.
        METHODS = {
          "scrum" => :scrum, "scrumteam" => :scrum,
          "kanban" => :kanban, "kanbanteam" => :kanban,
          "safe" => :release_train, "releasetrain" => :release_train, "agilereleasetrain" => :release_train,
          "waterfall" => :waterfall, "waterval" => :waterfall,
          "prince2" => :prince2,
          "pm2" => :pm2, "pm2agile" => :pm2_agile,
          "tasklist" => :task_list, "takenlijst" => :task_list, "simple" => :task_list
        }.freeze

        # The label of these says it all. The others name the way of working after it: "Project · PM²".
        # A release train is one whatever the administrator called it ("SAFe", "Agile release train").
        PLAIN = %i[scrum kanban task_list release_train].freeze

        Kind = Struct.new(:key, :method_name) do
          def tone = ICONS.fetch(key).first
          def path = ICONS.fetch(key).last

          # "Scrum team", "Project"
          def name = I18n.t("thematiq.shell.project_kind.#{key}")

          # "Scrum team", "Project · Waterfall"
          def label
            method_name.nil? || PLAIN.include?(key) ? name : "#{name} · #{method_name}"
          end
        end

        class << self
          def install!
            helper = ::Header::ProjectsHelper
            helper.prepend(NodeLabel) unless helper.ancestors.include?(NodeLabel)

            row = ::Projects::RowComponent
            row.prepend(Row) unless row.ancestors.include?(Row)

            require "open_project/thematiq/shell/project_kind_column"
            ProjectKindColumn.install!
            ::SortHelper.prepend(NoFilter) unless ::SortHelper.ancestors.include?(NoFilter)
          end

          def for(project, user = ::User.current)
            pick(project.workspace_type, ways_of_working(user)[project.id])
          end

          # The kind for core's workspace type and the value of the attribute. No Rails, so the tests can call it.
          def pick(workspace_type, value)
            value = value.to_s.strip
            value = nil if value.empty?
            base = %w[portfolio program].include?(workspace_type.to_s) ? workspace_type.to_sym : :project
            method = METHODS[fold(value)]

            # A portfolio stays a portfolio whatever its parts work with, and a program is a release train or a program.
            key = if base == :portfolio || method.nil? || (base == :program && method != :release_train)
                    base
                  else
                    method
                  end
            Kind.new(key, value)
          end

          # The icon on its tile. The label is always in the text beside it, so the icon is decoration.
          # scope marks the tile of the switcher button: stylesheets/shell/30-nested-menu.css only applies to a
          # menu that holds it, so core's menu is back whenever the switcher override is off.
          def tile(key, size: nil, scope: false)
            tone, path = ICONS.fetch(key)
            classes = ["thematiq-kind", "thematiq-kind--#{tone}", ("thematiq-kind--#{size}" if size),
                       ("thematiq-project--kind" if scope)].compact.join(" ")
            # Every value is escaped, although key and path come from ICONS: size is the caller's.
            html = %(<span class="#{ERB::Util.html_escape(classes)}" data-kind="#{ERB::Util.html_escape(key)}" aria-hidden="true">) +
                   %(<svg viewBox="0 0 24 24"><path d="#{ERB::Util.html_escape(path)}"/></svg></span>)
            html.html_safe # rubocop:disable Rails/OutputSafety -- every interpolated value is escaped above
          end

          private

          # "PM²-Agile" gives "pm2agile".
          def fold(value)
            value.to_s.unicode_normalize(:nfkd).downcase.gsub(/[^a-z0-9]/, "")
          end

          # project id => value, for every project whose attributes this user may see. Read once per request: the
          # switcher and the projects table ask for many projects at once.
          def ways_of_working(user)
            ::RequestStore.fetch("thematiq_ways_of_working_#{user.id}") { read_ways_of_working(user) }
          end

          def read_ways_of_working(user)
            field = ::ProjectCustomField.visible(user).where(field_format: "list")
                                        .find_by("LOWER(custom_fields.name) = ?", ATTRIBUTE.downcase)
            return {} if field.nil?

            names = field.custom_options.to_h { |option| [option.id.to_s, option.value] }
            readable = ::ProjectCustomFieldProjectMapping
                         .where(custom_field_id: field.id,
                                project_id: ::Project.allowed_to(user, :view_project_attributes).select(:id))
            ::CustomValue.where(custom_field_id: field.id, customized_type: "Project", customized_id: readable.select(:project_id))
                         .pluck(:customized_id, :value).to_h.transform_values { |id| names[id] }.compact
          end
        end

        # The rows of the project switcher: the icon, the name and the kind under it.
        module NodeLabel
          def project_node_label(project, favorited: false, query_terms: [])
            kind = ProjectKind.for(project)
            text = safe_join([super, content_tag(:span, kind.label, class: "thematiq-kind-row__label")])
            content_tag(:span, safe_join([ProjectKind.tile(kind.key), content_tag(:span, text, class: "thematiq-kind-row__text")]),
                        class: "thematiq-kind-row")
          end

          private

          # The kind under the name says it for every project.
          def show_workspace_type_badge?(_project) = false
        end

        # The menu on the header of a column offers "Filter by" unless told there is no filter. The kind has none:
        # the filter on the project attribute does that.
        module NoFilter
          def find_filter_for_column(column, filter_mapping)
            column.to_s == COLUMN.to_s ? nil : super
          end
        end

        # The projects table: the icon before the name, and the kind in a column of its own.
        module Row
          def name_link_section
            safe_join([ProjectKind.tile(ProjectKind.for(project).key), super])
          end

          def column_value(column)
            column.attribute == COLUMN ? ProjectKind.for(project).name : super
          end
        end
      end
    end
  end
end
