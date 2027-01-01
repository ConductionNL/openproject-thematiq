# frozen_string_literal: true

module OpenProject
  module Thematiq
    module Shell
      # Home and My page as one page.
      #
      # In OpenProject, Home is a page of fixed blocks rendered on the server, and My page is a grid
      # of widgets per user, drawn by the Angular element "opce-my-page". That element always loads
      # the grid of the My page, whatever page it sits on. So for a signed in user Home renders the
      # greeting, the administrator's welcome text, the user's own grid, and then the Home blocks
      # that have no widget. The address of My page leads to Home, and the menus show one item.
      #
      # An anonymous visitor gets OpenProject's own Home, unchanged: My page needs a user.
      #
      # Written against OpenProject 17.9.1:
      #   app/controllers/homescreen_controller.rb                (index)
      #   app/views/homescreen/index.html.erb                     (what the merged page must keep)
      #   app/components/homescreen/blocks_grid_component.rb      (takes anything that answers [:blocks])
      #   config/initializers/homescreen.rb                       (the block named "welcome")
      #   modules/my_page/app/controllers/my/page_controller.rb   (show)
      # CoreGuard holds their checksums. Shell.install! skips this module when they differ.
      module Home
        # The menus that list My page next to Home.
        MENUS = %i[top_menu global_menu account_menu].freeze
        WELCOME_BLOCK = "welcome"
        # Where another plugin's block may go. The merged page has one place: after the person's own grid.
        POSITIONS = %i[after_grid].freeze

        # A block another plugin adds to Home. `component` is a class whose instance the view renders.
        Block = Struct.new(:key, :component, :title, :position, keyword_init: true)

        @blocks = []

        # Adds a block to the merged Home, after the person's grid, in the order of registration. Registering a key
        # again replaces its block in place, so a reload of the code does not show it twice. The plugin reads no data
        # of the block: the component fetches its own.
        def self.register_block(key, component_class, title: nil, position: :after_grid)
          key = key.to_s
          raise ArgumentError, "a Home block needs a key" if key.strip.empty?
          raise ArgumentError, "a Home block needs a component class" unless component_class.respond_to?(:new)
          raise ArgumentError, "unknown Home block position #{position.inspect}" unless POSITIONS.include?(position)

          block = Block.new(key:, component: component_class, title: (title.to_s.strip.empty? ? key.tr("_-", "  ").capitalize : title.to_s), position:)
          index = @blocks.index { |candidate| candidate.key == key }
          index ? @blocks[index] = block : @blocks << block
          block
        end

        # The blocks to show this person, in registration order: none for an anonymous visitor.
        def self.blocks_for(user, position: :after_grid)
          return [] unless user&.logged?

          @blocks.select { |block| block.position == position }
        end

        # What a view calls for one block. A block that raises is left out and logged in one line, so it cannot
        # take Home down with it.
        def self.render_block(block, view, logger:)
          view.render(block.component.new)
        rescue StandardError => e
          logger.error("[openproject-thematiq] home block #{block.key} failed: #{e.class}: #{e.message}")
          nil
        end

        # Forgets every registered block; for tests.
        def self.reset_blocks!
          @blocks = []
        end

        def self.install!
          controller = ::HomescreenController
          controller.prepend(HomePage) unless controller.ancestors.include?(HomePage)

          my_page = ::My::PageController
          my_page.prepend(MyPage) unless my_page.ancestors.include?(MyPage)

          return if @menus_changed

          @menus_changed = true
          MENUS.each do |menu_name|
            ::Redmine::MenuManager.map(menu_name) { |menu| menu.delete(:my_page) }
          end
        end

        # The Home blocks without the welcome text, which the merged page shows above the grid.
        # The answer has the one method Homescreen::BlocksGridComponent asks for.
        def self.other_blocks(homescreen)
          { blocks: Array(homescreen[:blocks]).reject { |block| block[:name].to_s == WELCOME_BLOCK } }
        end

        # Whether the administrator's welcome text is on, from the block's own condition.
        def self.welcome?(homescreen)
          block = Array(homescreen[:blocks]).find { |candidate| candidate[:name].to_s == WELCOME_BLOCK }
          !block.nil? && (block[:if].nil? || block[:if].call)
        end

        module HomePage
          def index
            super
            return if performed? || !User.current.logged?

            render "thematiq/shell/home", layout: "no_menu"
          end
        end

        module MyPage
          def show
            redirect_to home_path
          end
        end
      end
    end
  end
end
