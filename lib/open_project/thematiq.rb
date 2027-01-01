# frozen_string_literal: true

require "open_project/thematiq/version"

module OpenProject
  # Gives OpenProject the same shell as a Nextcloud themed with thematiq.
  #
  # Layout of this namespace:
  #   OpenProject::Thematiq::Engine      the Rails engine and plugin registration
  #   OpenProject::Thematiq::Hooks       the view hooks (page head)
  #   OpenProject::Thematiq::Tokens      the token model: token set, validator, last resort values
  #   OpenProject::Thematiq::Catalogue   the design systems that ship with the plugin
  #   OpenProject::Thematiq::Variables   the variable layer: tokens to CSS variables
  #   OpenProject::Thematiq::Stylesheet  the variable layer plus the static layers in stylesheets/
  #   OpenProject::Thematiq::Store       what the plugin keeps in OpenProject's settings
  #   OpenProject::Thematiq::Shell       the shared top bar and the project menu
  module Thematiq
    ROOT = File.expand_path("../..", __dir__)
    STYLESHEET_DIR = File.join(ROOT, "stylesheets")

    require "open_project/thematiq/tokens"
    require "open_project/thematiq/catalogue"
    require "open_project/thematiq/preview"
    require "open_project/thematiq/editor"
    require "open_project/thematiq/custom_draft"
    require "open_project/thematiq/transfer"
    require "open_project/thematiq/figma"
    require "open_project/thematiq/contrast"
    require "open_project/thematiq/uploads"
    require "open_project/thematiq/assets"
    require "open_project/thematiq/variables/generator"
    require "open_project/thematiq/stylesheet"
    require "open_project/thematiq/scopes"
    require "open_project/thematiq/bundle"
    require "open_project/thematiq/diff"
    require "open_project/thematiq/trial"
    require "open_project/thematiq/short_form"
    require "open_project/thematiq/health"
    require "open_project/thematiq/read_api"
    require "open_project/thematiq/compliance"
    require "open_project/thematiq/metrics"
    require "open_project/thematiq/boot_bundle"
    require "open_project/thematiq/css_tokens"
    require "open_project/thematiq/custom_css"
    require "open_project/thematiq/nlds_converter"
    require "open_project/thematiq/email"
    require "open_project/thematiq/icons"
    require "open_project/thematiq/frontend_build"
    require "open_project/thematiq/icon_packs"
    require "open_project/thematiq/design_systems"
    require "open_project/thematiq/gallery"
    require "open_project/thematiq/gallery/client"
    require "open_project/thematiq/federation"

    # The token set the page being drawn is styled with: the page's own when the head hooks worked it out
    # (PageScope, a design system per project), else the instance's.
    # It never raises. A design plugin must not be the reason a page fails, least of all an error page
    # that is shown because the database is away. Then the default design system is used.
    # The icon pack of the page being drawn (ast-icon-pack): the administrator's choice, else what the token set's
    # design system names. A custom design system follows the one it is based on.
    # @spec openspec/specs/icon-packs/spec.md#requirement-the-pack-follows-the-design-system-of-the-active-token-set
    def self.icon_pack(store: Store.new, token_set: active_token_set)
      base_id = store.custom_draft(token_set.id)&.base&.id
      IconPacks.resolve(token_set.id, choice: store.icon_pack_choice, base_id:)
    end

    # The pack's drawing as the page carries it, for the frontend module. nil on the default route, where nothing
    # would read it, and when no pack draws OpenProject's icons. It never raises.
    # @spec openspec/specs/icon-packs/spec.md#requirement-a-pack-icon-fits-an-octicon-or-the-pack-is-not-drawn
    def self.icon_pack_payload
      return nil unless FrontendBuild.cached_status.linked?

      pack = icon_pack.drawn_by
      pack && IconPacks.payload(pack)
    rescue StandardError
      nil
    end

    # @spec openspec/specs/scopes/spec.md#requirement-the-most-specific-choice-wins-and-a-modules-choice-reaches-the-content-only
    def self.active_token_set
      current_page_scope&.page_set || Store.new.active_token_set
    rescue StandardError
      Catalogue.bundled.default
    end

    # The design systems of the page being drawn, when the head hooks worked them out. Outside Rails, nil.
    # @spec openspec/specs/scopes/spec.md#requirement-the-most-specific-choice-wins-and-a-modules-choice-reaches-the-content-only
    def self.current_page_scope
      defined?(PageScope) && defined?(RequestStore) ? PageScope.current : nil
    end

    # Works out the design systems of the page being drawn, once per request. The head hooks call it first.
    # @spec openspec/specs/scopes/spec.md#requirement-the-most-specific-choice-wins-and-a-modules-choice-reaches-the-content-only
    def self.scope_page(project:, controller:)
      PageScope.for(project:, controller:)
    rescue StandardError
      nil
    end

    # The variable layer for the content area, when a module's design system differs from the page's. Else nil.
    # @spec openspec/specs/style-layer/spec.md#requirement-the-static-layers-read-only-what-the-variable-layer-writes
    def self.content_stylesheet
      set = current_page_scope&.content_only_set
      set ? Stylesheet.content_css(set) : nil
    rescue StandardError
      nil
    end

    # The CSS the head hook inlines on every page that uses the base layout.
    # @spec openspec/specs/style-layer/spec.md#requirement-the-static-layers-read-only-what-the-variable-layer-writes
    def self.stylesheet
      Stylesheet.css(active_token_set)
    end

    # The variable layer for the meta hook, which every layout with OpenProject's shared head calls.
    # @spec openspec/specs/style-layer/spec.md#requirement-the-static-layers-read-only-what-the-variable-layer-writes
    def self.early_stylesheet
      Stylesheet.early_css(active_token_set)
    end

    # The @font-face rules for the fonts of the active design system, which the plugin serves itself.
    # root is the path OpenProject is mounted under, empty when it runs at the top of its host.
    # The logo rule is the shell's: OpenProject::Thematiq::Shell::Logo.
    # @spec openspec/specs/style-layer/spec.md#requirement-the-static-layers-read-only-what-the-variable-layer-writes
    def self.asset_stylesheet(root: "")
      css = Assets.bundled.font_face_css(active_token_set, root:)
      content = current_page_scope&.content_only_set
      content ? [css, Assets.bundled.font_face_css(content, root:)].reject(&:blank?).join("\n") : css
    end

    # The favicon and touch icon of the active design system, as attributes for link elements.
    # Empty unless an administrator uploaded them. It never raises, for the same reason as above.
    # @spec openspec/specs/uploads/spec.md#requirement-an-uploaded-logo-icon-and-background-win-over-the-bundled-ones
    def self.icon_links(root: "")
      Assets.bundled.icon_links(active_token_set, root:)
    rescue StandardError
      []
    end

    require "open_project/thematiq/engine" if defined?(::Rails::Engine)
  end
end
