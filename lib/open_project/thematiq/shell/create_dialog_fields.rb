# frozen_string_literal: true

module OpenProject
  module Thematiq
    module Shell
      # The fields of the OpCreateWorkPackage board that core's create dialog leaves out: Parent, Assignee, Priority,
      # Start date and Due date, and, when a Nextcloud address is set, "Link the project folder in Nextcloud".
      #
      # Core's form, WorkPackages::Dialogs::CreateForm, renders the type, the subject, the description and the
      # required custom fields, then a hidden field for every other attribute the work package already has. The
      # plugin prepends two methods to it:
      #
      #   render_custom_fields   adds the board's fields with core's own form inputs (the work package and user
      #                          autocompleters, a select list, date fields), each only when core's create contract
      #                          lets this user write that attribute; then calls core's method.
      #   writable_attributes    leaves the attributes it rendered out of core's hidden fields, so the visible field
      #                          is the one that is sent.
      #
      # The values go in work_package[...] like core's own fields, so core's controller permits them, CreateService
      # sets and validates them, and errors show in the dialog. On a change of type core redraws the form with what
      # was filled in.
      #
      # Written against app/forms/work_packages/dialogs/create_form.rb of OpenProject 17.9.1, which CoreGuard checks
      # in the part create_dialog. When it differs, this is not installed and core's form renders as it is.
      module CreateDialogFields
        # Board field => the work package attribute it writes.
        ATTRIBUTES = {
          parent: "parent_id",
          assignee: "assigned_to_id",
          priority: "priority_id",
          start_date: "start_date",
          due_date: "due_date"
        }.freeze

        def self.install!
          form = ::WorkPackages::Dialogs::CreateForm
          form.prepend(FormFields) unless form.ancestors.include?(FormFields)
          @installed = true
        end

        def self.installed?
          @installed == true
        end

        # The attributes the dialog renders for a contract that lets the user write `writable`.
        def self.rendered(writable)
          ATTRIBUTES.values.select { |attribute| writable.include?(attribute) }
        end

        # Both names an attribute goes by in core's lists: with and without "_id".
        def self.names(attributes)
          attributes.flat_map { |attribute| [attribute, attribute.delete_suffix("_id")] }.uniq
        end

        # Lets another plugin keep types out of the Parent field, openproject-portfoliq's register types for
        # example. The block gets the types a parent could have and returns the ones it may have. A second
        # registration under the same key replaces the first. A filter that raises is skipped, and the log says
        # so once per key. The plugin reads no data of the plugin that registers one.
        def self.register_parent_filter(key, &block)
          raise ArgumentError, "a parent filter needs a block" unless block

          parent_filters[key.to_s] = block
        end

        def self.parent_filters
          @parent_filters ||= {}
        end

        # For tests: forget every registered parent filter.
        def self.reset_parent_filters!
          @parent_filters = {}
          @logged_parent_filters = nil
        end

        # The types a parent may have, after every registered filter. A filter can only take types away.
        def self.parent_types(types)
          parent_filters.reduce(types.to_a) do |kept, (key, filter)|
            result = filter.call(kept.dup)
            raise TypeError, "returned #{result.class}, not a list" unless result.is_a?(Array)

            wanted = result
            kept.select { |type| wanted.include?(type) }
          rescue StandardError => e
            log_parent_filter_failure(key, e)
            kept
          end
        end

        # The API filters of the Parent field: work packages of these projects and, when another plugin narrowed
        # them, of these types only. A type filter that keeps nothing offers no parent at all.
        def self.parent_candidate_filters(project_ids, type_ids = nil)
          filters = [{ name: "project", operator: "=", values: project_ids.map(&:to_s) }]
          return filters if type_ids.nil?

          filters << { name: "type", operator: "=", values: type_ids.empty? ? ["0"] : type_ids.map(&:to_s) }
        end

        # The assignee the dialog starts with: the one the work package has, else the person when they may be
        # assigned in the project, else nobody.
        def self.default_assignee_id(current, user_id, assignable)
          current || (user_id if assignable)
        end

        def self.log_parent_filter_failure(key, error)
          @logged_parent_filters ||= {}
          return if @logged_parent_filters[key]

          @logged_parent_filters[key] = true
          return unless defined?(::Rails) && ::Rails.respond_to?(:logger) && ::Rails.logger

          ::Rails.logger.error("[openproject-thematiq] The parent filter #{key} was skipped: #{error.class}: #{error.message}")
        end
        private_class_method :log_parent_filter_failure

        module FormFields
          def render_custom_fields(form:)
            begin
              thematiq_board_fields(form)
            rescue StandardError => e
              @thematiq_rendered = []
              Rails.logger.error("[openproject-thematiq] The board's fields of the create dialog are off: #{e.class}: #{e.message}")
            end
            super
          end

          private

          def writable_attributes
            rendered = Array(@thematiq_rendered)
            return super if rendered.empty?

            super - CreateDialogFields.names(rendered)
          end

          def thematiq_board_fields(form)
            rendered = CreateDialogFields.rendered(contract.writable_attributes)
            @thematiq_rendered = []
            rendered.each do |attribute|
              send(:"thematiq_#{attribute}_field", form)
              @thematiq_rendered << attribute
            end
            thematiq_nextcloud_note(form)
          end

          def thematiq_parent_id_field(form)
            form.work_package_autocompleter(
              name: :parent_id,
              label: ::WorkPackage.human_attribute_name(:parent),
              wrapper_data_attributes: { "thematiq-field": "parent" },
              autocomplete_options: {
                focusDirectly: false,
                openDirectly: false,
                appendTo: wrapper_id,
                inputValue: work_package.parent_id,
                filters: thematiq_parent_filters,
                data: { "test-selector": "thematiq-create-parent" }
              }
            )
          end

          # Work packages of the project and of the ancestors this person may see, of the types other plugins allow.
          def thematiq_parent_filters
            project = work_package.project
            return [] if project.nil?

            ids = project.self_and_ancestors.visible(User.current).pluck(:id)
            ids |= [project.id]
            type_ids = CreateDialogFields.parent_filters.empty? ? nil : CreateDialogFields.parent_types(::Type.all).map(&:id)
            CreateDialogFields.parent_candidate_filters(ids, type_ids)
          end

          def thematiq_default_assignee_id
            CreateDialogFields.default_assignee_id(work_package.assigned_to_id, User.current.id, thematiq_assignable?)
          end

          # Whether the person may be assigned in the project, as core's assignee list decides.
          def thematiq_assignable?
            project = work_package.project
            return false if project.nil? || !User.current.logged?

            ::Principal.possible_assignee(project).exists?(id: User.current.id)
          rescue StandardError => e
            Rails.logger.error("[openproject-thematiq] Could not tell whether the person may be assigned: #{e.class}: #{e.message}")
            false
          end

          def thematiq_assigned_to_id_field(form)
            form.autocompleter(
              name: :assigned_to_id,
              label: ::WorkPackage.human_attribute_name(:assigned_to),
              wrapper_data_attributes: { "thematiq-field": "assignee" },
              autocomplete_options: {
                component: "opce-user-autocompleter",
                defaultData: false,
                placeholder: I18n.t(:label_user_search),
                resource: "principals",
                url: ::API::V3::Utilities::PathHelper::ApiV3Path.principals,
                searchKey: "any_name_attribute",
                filters: [
                  { name: "type", operator: "=", values: %w[User Group PlaceholderUser] },
                  { name: "status", operator: "!", values: [::Principal.statuses["locked"].to_s] },
                  { name: "member", operator: "=", values: [work_package.project_id.to_s] }
                ],
                inputValue: thematiq_default_assignee_id,
                focusDirectly: false,
                appendTo: wrapper_id,
                data: { "test-selector": "thematiq-create-assignee" }
              }
            )
          end

          def thematiq_priority_id_field(form)
            form.select_list(
              name: :priority_id,
              label: ::WorkPackage.human_attribute_name(:priority),
              data: { "thematiq-field": "priority" }
            ) do |list|
              ::IssuePriority.active.each do |priority|
                list.option(label: priority.name, value: priority.id, selected: work_package.priority_id == priority.id)
              end
            end
          end

          def thematiq_start_date_field(form)
            form.text_field(name: :start_date, type: "date", label: ::WorkPackage.human_attribute_name(:start_date),
                            data: { "thematiq-field": "start-date" })
          end

          def thematiq_due_date_field(form)
            form.text_field(name: :due_date, type: "date", label: ::WorkPackage.human_attribute_name(:due_date),
                            data: { "thematiq-field": "due-date" })
          end

          # Nothing in the plugin can link a folder: OpenProject's Nextcloud integration links project folders
          # through a file storage, set up per project by an administrator. So the board's checkbox shows, when a
          # Nextcloud address is set, as a disabled box with a note that says so. It has no name: nothing is sent.
          def thematiq_nextcloud_note(form)
            return if Shell.nextcloud_url.nil?

            label = I18n.t("thematiq.shell.create_dialog.nextcloud_folder")
            note = I18n.t("thematiq.shell.create_dialog.nextcloud_folder_note")
            # The markup is built here, not in the block: the block runs when the dialog renders, and a failure
            # there would take the whole dialog down instead of only this line.
            h = helpers
            box = h.tag.input(type: "checkbox", disabled: true, "aria-describedby": "thematiq-create-nextcloud-note")
            html = h.content_tag(:div, class: "thematiq-create__nextcloud", data: { "thematiq-field": "nextcloud" }) do
              h.safe_join([
                h.content_tag(:label, h.safe_join([box, label]), class: "thematiq-create__check"),
                h.content_tag(:p, note, id: "thematiq-create-nextcloud-note", class: "thematiq-create__note")
              ])
            end
            form.html_content { html }
          end
        end
      end
    end
  end
end
