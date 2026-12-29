# frozen_string_literal: true

module OpenProject
  module Thematiq
    module Shell
      # The Gantt page as the OpGantt board draws it. OpenProject draws the chart in Angular, so nothing here
      # replaces core: stylesheets/shell/60-gantt.css restyles core's own markup, and assets/gantt.js adds what
      # the board has and core does not render: Today, the zoom list, the view switch,
      # Export PDF, the legend, the board's header labels and the dependency lines (core draws its lines for
      # rows of 40 px; the table rows here follow --table-timeline--row-height in geometry/10-variables.css).
      #
      # The views of the board ("All open", "Milestones only") are the pills every module has, see Shell::ProjectMenu.
      #
      # Everything is scoped to the class "thematiq-gantt" on the body, which only the script sets. When a
      # guarded core file differs from OpenProject 17.9.1, the partial renders no script, so the class is never
      # set and core's own Gantt shows with the plugin's colours. See docs/shell-structure.md, "The Gantt page".
      module Gantt
        SCRIPT_PATH = File.expand_path("assets/gantt.js", __dir__)
        CONTROLLER = "gantt/gantt"

        def self.installed?
          return @installed unless @installed.nil?

          @installed = CoreGuard.changed_files(part: :gantt).empty?
        end

        # Tests set this back.
        def self.reset!
          @installed = nil
        end

        def self.script
          @script ||= File.read(SCRIPT_PATH)
        end

        # The script is only for the Gantt page of a project.
        def self.page?(controller:, project:)
          return false unless project && controller.respond_to?(:controller_path)

          controller.controller_path == CONTROLLER && controller.action_name == "index"
        end

        # What the script needs, as one JSON object. `t` translates a key under thematiq.shell.gantt.
        def self.kit(texts:)
          { texts: }
        end

        TEXT_KEYS = %w[
          today zoom zoom_levels.days zoom_levels.weeks zoom_levels.months
          zoom_levels.quarters zoom_levels.years view view_table view_board view_gantt export_pdf legend_label
          legend_bar legend_parent legend_milestone legend_follows timeline_label
        ].freeze

        def self.texts(translate)
          TEXT_KEYS.to_h { |key| [key.tr(".", "_"), translate.call("thematiq.shell.gantt.#{key}")] }
        end
      end
    end
  end
end
