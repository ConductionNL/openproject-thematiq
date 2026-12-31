# frozen_string_literal: true

module OpenProject
  module Thematiq
    module Shell
      # The kind of a project as a column of the projects table, through the registry core has for its own columns.
      # So it is in "Configure view", in Administration > Projects > Project lists, in saved lists and in exports.
      # It is not on by default: which columns a list starts with is the administrator's setting.
      #
      # The way of working itself needs no column here: it is a project attribute, and core has those as columns.
      #
      # Loaded by ProjectKind.install!, because it needs core's classes.
      class ProjectKindColumn < ::Queries::Selects::Base
        def self.key = ProjectKind::COLUMN

        def self.install!
          return if ::Queries::Register.selects[::ProjectQuery].include?(self)

          ::Queries::Register.select(::ProjectQuery, self)
          ::Exports::Register.formatter(::Project, Export)
        end

        def caption = I18n.t("thematiq.shell.project_kind_column")

        # The same value in the CSV, XLS and PDF exports of the list.
        class Export < ::Exports::Formatters::Default
          def self.apply?(attribute, _export_format) = attribute.to_sym == ProjectKind::COLUMN

          protected

          def retrieve_value(project) = ProjectKind.for(project).name
        end
      end
    end
  end
end
