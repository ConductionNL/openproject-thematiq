# frozen_string_literal: true

module OpenProject
  module Thematiq
    module Tokens
      # thematiq's full vocabulary: every token name its token sets write, without the "--nldesign-" prefix,
      # and the kind of value each one takes. A token set holds these in an optional flat "vocabulary" block
      # beside its "tokens". See docs/design/full-vocabulary.md.
      #
      # Read from thematiq's css/tokens/ (light and dark files, 65 sets) on 13 October 2026. Left out on purpose:
      #   - the seventeen names that are roles: they live in "tokens", under the role's name (ROLE_NAMES).
      #   - names whose value is an address or an image: logo-url, brand-stripe-image, brand-stripe-image-inverse,
      #     hero-decoration-image, login-watermark-image. A logo is a file in the plugin, never an address.
      #   - hero-image-clip-path: a shape with calc(), which no allow-list here reads safely.
      #
      # A value no set fills keeps OpenProject's own value. Nothing in this list is derived from the roles.
      # The plugin draws some keys (DRAWN) and carries the rest through export, import and Figma untouched.
      # @spec openspec/specs/design-tokens/spec.md#requirement-the-vocabulary-carries-thematiqs-fuller-set-of-values-light-and-dark
      module Vocabulary
        PREFIX = "--nldesign-"

        KINDS = {
          "animation-quick" => :duration, "animation-slow" => :duration, "body-font-family" => :font_family,
          "border-radius-pill" => :length, "border-radius-rounded" => :length, "border-radius-small" => :length,
          "brand-stripe-color-1" => :color, "brand-stripe-color-2" => :color, "brand-stripe-color-3" => :color,
          "brand-stripe-height" => :length, "brand-stripe-ratio-1" => :number, "brand-stripe-ratio-2" => :number,
          "brand-stripe-ratio-3" => :number, "color-accent-light" => :color, "color-accent-text" => :color,
          "color-action-text" => :color, "color-background-darker" => :color, "color-button-primary-background" => :color,
          "color-button-primary-border" => :color, "color-button-primary-hover" => :color,
          "color-button-primary-text" => :color, "color-error" => :color, "color-error-hover" => :color,
          "color-error-rgb" => :rgb_triplet, "color-favorite" => :color, "color-focus" => :color,
          "color-focus-rgb" => :rgb_triplet, "color-footer-background" => :color, "color-footer-text" => :color,
          "color-header-background" => :color, "color-header-text" => :color, "color-info" => :color,
          "color-info-rgb" => :rgb_triplet, "color-link-hover" => :color, "color-link-visited" => :color,
          "color-logo-background" => :color, "color-nav-background" => :color, "color-nav-text" => :color,
          "color-placeholder-dark" => :color, "color-placeholder-light" => :color, "color-primary-light-hover" => :color,
          "color-primary-text" => :color, "color-success" => :color, "color-success-rgb" => :rgb_triplet,
          "color-surface" => :color, "color-text-light" => :color, "color-warning" => :color,
          "color-warning-rgb" => :rgb_triplet, "component-badge-background-color" => :color, "component-badge-color" => :color,
          "component-button-active-background-color" => :color, "component-button-active-color" => :color,
          "component-button-border-color" => :color, "component-button-color" => :color,
          "component-button-disabled-background-color" => :color, "component-button-disabled-border-color" => :color,
          "component-button-disabled-color" => :color, "component-button-error-color" => :color,
          "component-button-focus-border-color" => :color, "component-button-hover-background-color" => :color,
          "component-button-hover-border-color" => :color, "component-button-hover-color" => :color,
          "component-button-primary-action-background-color" => :color,
          "component-button-primary-action-border-color" => :color, "component-button-primary-action-color" => :color,
          "component-button-primary-action-hover-background-color" => :color,
          "component-button-primary-action-hover-color" => :color, "component-button-secondary-action-border-color" => :color,
          "component-button-secondary-action-color" => :color,
          "component-button-secondary-action-hover-background-color" => :color,
          "component-content-card-shadow-color" => :color, "component-content-surface-background-color" => :color,
          "component-form-field-label-color" => :color, "component-form-fieldset-border-color" => :color,
          "component-form-select-border-color" => :color, "component-form-select-focus-border-color" => :color,
          "component-heading-1-color" => :color, "component-heading-1-font-size" => :length,
          "component-heading-2-color" => :color, "component-heading-2-font-size" => :length,
          "component-heading-3-color" => :color, "component-heading-3-font-size" => :length,
          "component-heading-4-color" => :color, "component-heading-4-font-size" => :length,
          "component-heading-5-color" => :color, "component-heading-5-font-size" => :length,
          "component-heading-6-color" => :color, "component-heading-6-font-size" => :length,
          "component-heading-color" => :color, "component-heading-font-family" => :font_family,
          "component-link-color" => :color, "component-link-hover-color" => :color, "component-link-visited-color" => :color,
          "component-navigation-active-background-color" => :color, "component-navigation-active-color" => :color,
          "component-navigation-badge-background-color" => :color, "component-navigation-badge-color" => :color,
          "component-ordered-list-color" => :color, "component-paragraph-color" => :color,
          "component-separator-border-color" => :color, "component-status-badge-error-background-color" => :color,
          "component-status-badge-error-color" => :color, "component-status-badge-info-background-color" => :color,
          "component-status-badge-info-color" => :color, "component-status-badge-success-background-color" => :color,
          "component-status-badge-success-color" => :color, "component-status-badge-warning-background-color" => :color,
          "component-status-badge-warning-color" => :color, "component-table-border-color" => :color,
          "component-table-header-background-color" => :color, "component-table-header-color" => :color,
          "component-table-header-font-weight" => :font_weight, "component-table-row-hover-background-color" => :color,
          "component-textbox-background-color" => :color, "component-textbox-border-color" => :color,
          "component-textbox-color" => :color, "component-textbox-disabled-background-color" => :color,
          "component-textbox-disabled-color" => :color, "component-textbox-focus-border-color" => :color,
          "component-textbox-hover-border-color" => :color, "component-textbox-invalid-border-color" => :color,
          "component-unordered-list-color" => :color, "header-border-bottom" => :border, "header-icon-filter" => :filter,
          "header-link-color" => :color, "hero-action-background-color" => :color, "hero-action-color" => :color,
          "hero-background-color" => :color, "hero-body-color" => :color, "hero-title-color" => :color,
          "login-card-shadow-color" => :color, "login-secondary-border-color" => :color, "login-watermark-opacity" => :number,
          "logo-bottom" => :offset, "logo-center" => :length, "logo-filter" => :filter, "logo-height" => :length,
          "logo-inset" => :length, "logo-top" => :offset, "logo-width" => :length, "nav-link-color" => :color,
          "size-lint" => :length, "size-lint-height" => :length, "website-alert-info-border-width" => :length,
          "website-attention-background-color" => :color, "website-attention-border-color" => :color,
          "website-attention-color" => :color, "website-badge-border-radius" => :length, "website-band-max-width" => :size,
          "website-border-radius" => :length, "website-border-radius-large" => :length,
          "website-button-font-weight" => :font_weight, "website-color-text-muted" => :color,
          "website-content-font-size" => :length, "website-control-border-width" => :length,
          "website-date-month-text-transform" => :text_transform, "website-header-gutter" => :length,
          "website-header-max-width" => :size, "website-heading-1-font-size" => :length,
          "website-heading-2-font-size" => :length, "website-heading-3-font-size" => :length,
          "website-hero-search-label-font-size" => :length, "website-hero-search-label-font-weight" => :font_weight,
          "website-lead-font-size" => :length, "website-logo-height" => :length, "website-logo-text-size" => :length,
          "website-logo-width" => :length, "website-nav-current-color" => :color, "website-nav-current-in-line" => :number,
          "website-notice-background-color" => :color, "website-notice-border-color" => :color,
          "website-notice-border-width" => :length, "website-notice-color" => :color, "website-page-gutter" => :length,
          "website-page-max-width" => :size, "website-page-title-line-height" => :line_height,
          "website-page-title-size" => :length, "website-placeholder-background-color" => :color,
          "website-step-current-background-color" => :color, "website-step-current-color" => :color,
          "website-step-done-color" => :color, "website-step-done-mark-color" => :color, "website-step-marker-size" => :length,
          "website-tab-current-color" => :color, "website-tab-line-color" => :color,
          # Added with the catalogue of thematiq main 50973220 (workspace-demo#405).
          "color-focus-ring" => :color, "color-primary-light-text" => :color,
          "component-button-font-weight" => :font_weight,
          "component-dashboard-card-header-border-style" => :border,
          "component-heading-1-font-weight" => :font_weight, "component-heading-2-font-weight" => :font_weight,
          "component-status-badge-neutral-background-color" => :color, "component-status-badge-neutral-color" => :color,
          "login-brand-stripe-height" => :length, "website-button-padding-block" => :length,
          "website-button-padding-inline" => :length, "website-card-border-color" => :color,
          "website-control-border-color" => :color, "website-control-font-size" => :length,
          # The rest of thematiq main's vocabulary: each key gets the kind every catalogue value of it passes.
          "color-error-text" => :color, "component-button-border-radius" => :length,
          "component-form-select-border-radius" => :length, "component-header-background-color" => :color,
          "component-header-color" => :color, "component-header-hover-background-color" => :color,
          "component-login-box-border-color" => :color, "component-login-box-border-radius" => :length,
          "component-login-button-background-color" => :color, "component-login-button-color" => :color,
          "component-login-button-hover-background-color" => :color, "component-navigation-color" => :color,
          "component-textbox-border-radius" => :length, "font-weight-default" => :font_weight,
          "font-weight-element" => :font_weight, "font-weight-heading" => :font_weight,
          "nc-color-warning-text" => :color, "website-account-aside-gap" => :length,
          "website-account-aside-tint" => :color, "website-account-aside-tint-border-width" => :length,
          "website-account-aside-title-font-size" => :length,
          "website-account-aside-title-line-height" => :line_height, "website-account-button-border-width" => :length,
          "website-account-button-color" => :color, "website-account-button-font-weight" => :font_weight,
          "website-account-button-min-height" => :length, "website-account-button-padding-block" => :length,
          "website-account-button-padding-inline" => :length, "website-account-button-radius" => :length,
          "website-account-case-segment-current-color" => :color, "website-account-case-segment-done-color" => :color,
          "website-account-case-segment-gap" => :length, "website-account-case-segment-height" => :length,
          "website-account-case-segment-todo-color" => :color, "website-account-case-segment-turn-color" => :color,
          "website-account-case-tile-gap" => :length, "website-account-case-tile-min-height" => :length,
          "website-account-case-tile-padding" => :length,
          "website-account-case-tile-step-font-weight" => :font_weight,
          "website-account-case-tile-title-font-size" => :length,
          "website-account-case-tile-title-font-weight" => :font_weight, "website-account-case-tiles-gap" => :length,
          "website-account-check-intro-gap" => :length, "website-account-check-title-font-size" => :length,
          "website-account-check-title-line-height" => :line_height,
          "website-account-checklist-box-border-color" => :color, "website-account-checklist-box-offset" => :length,
          "website-account-checklist-done-background" => :color, "website-account-checklist-done-color" => :color,
          "website-account-checklist-done-title-color" => :color,
          "website-account-checklist-line-font-size" => :length,
          "website-account-checklist-line-font-weight" => :font_weight,
          "website-account-checklist-line-height" => :line_height,
          "website-account-checklist-link-font-weight" => :font_weight,
          "website-account-checklist-row-padding-block" => :length, "website-account-checklist-text-gap" => :length,
          "website-account-checklist-title-font-size" => :length,
          "website-account-checklist-title-font-weight" => :font_weight, "website-account-closing-gap" => :length,
          "website-account-content-inset" => :length, "website-account-content-padding-block-start" => :length,
          "website-account-greeting-gap" => :length, "website-account-greeting-line-font-size" => :length,
          "website-account-greeting-line-height" => :line_height,
          "website-account-greeting-line-line-height" => :line_height,
          "website-account-greeting-organisation-background" => :color,
          "website-account-greeting-organisation-border-color" => :color,
          "website-account-greeting-organisation-color" => :color,
          "website-account-greeting-organisation-font-size" => :length,
          "website-account-greeting-organisation-height" => :length,
          "website-account-greeting-organisation-icon-color" => :color,
          "website-account-greeting-strong-font-weight" => :font_weight,
          "website-account-greeting-text-max-width" => :length, "website-account-ground-color" => :color,
          "website-account-panel-background" => :color, "website-account-panel-border-color" => :color,
          "website-account-panel-border-width" => :length, "website-account-panel-padding" => :length,
          "website-account-panel-radius" => :length, "website-account-signin-inset" => :length,
          "website-account-signin-padding-block-start" => :length, "website-account-task-badge-font-size" => :length,
          "website-account-task-badge-font-weight" => :font_weight,
          "website-account-task-badge-info-background" => :color, "website-account-task-badge-info-color" => :color,
          "website-account-task-badge-line-height" => :line_height,
          "website-account-task-badge-success-background" => :color,
          "website-account-task-badge-success-color" => :color,
          "website-account-task-badge-warning-background" => :color,
          "website-account-task-badge-warning-color" => :color, "website-account-task-body-font-size" => :length,
          "website-account-task-body-font-weight" => :font_weight,
          "website-account-task-body-line-height" => :line_height,
          "website-account-task-button-min-height" => :length,
          "website-account-task-date-day-font-family" => :font_family,
          "website-account-task-date-day-font-size" => :length,
          "website-account-task-date-day-line-height" => :line_height, "website-account-task-date-height" => :length,
          "website-account-task-date-month-color" => :color, "website-account-task-date-month-gap" => :length,
          "website-account-task-date-month-opacity" => :font_weight, "website-account-task-date-size" => :length,
          "website-account-task-divider-color" => :color, "website-account-task-first-row-padding-start" => :length,
          "website-account-task-meta-color" => :color, "website-account-task-meta-font-weight" => :font_weight,
          "website-account-task-meta-opacity" => :font_weight, "website-account-task-panel-padding-block" => :length,
          "website-account-task-row-gap" => :length, "website-account-task-row-padding-block" => :length,
          "website-account-task-text-gap" => :length, "website-account-task-title-font-size" => :length,
          "website-account-task-title-font-weight" => :font_weight,
          "website-account-title-line-height" => :line_height, "website-account-title-size" => :length,
          "website-alert-error-background-color" => :color, "website-alert-error-border-color" => :color,
          "website-badge-font-size" => :length, "website-badge-line-height" => :line_height,
          "website-badge-padding-inline" => :length, "website-band-padding-block-end" => :length,
          "website-band-padding-block-start" => :length, "website-block-button-height" => :length,
          "website-block-button-outlined-height" => :length, "website-block-padding" => :length,
          "website-button-font-size" => :length, "website-button-min-block-size" => :length,
          "website-button-secondary-border-color" => :color, "website-color-text" => :color,
          "website-control-min-block-size" => :length, "website-eyebrow-font-family" => :font_family,
          "website-footer-column-gap" => :length, "website-footer-contact-font-size" => :length,
          "website-footer-contact-font-weight" => :font_weight, "website-footer-cta-font-weight" => :font_weight,
          "website-footer-cta-min-height" => :length, "website-footer-cta-padding-block" => :length,
          "website-footer-description-font-weight" => :font_weight, "website-footer-heading-color" => :color,
          "website-footer-heading-font-family" => :font_family, "website-footer-heading-font-size" => :length,
          "website-footer-heading-font-weight" => :font_weight, "website-footer-heading-letter-spacing" => :length,
          "website-footer-heading-text-transform" => :text_transform,
          "website-footer-legal-font-weight" => :font_weight, "website-footer-legal-gutter" => :length,
          "website-footer-link-font-size" => :length, "website-footer-logo-height" => :length,
          "website-footer-logo-width" => :length, "website-footer-name-size" => :length,
          "website-footer-padding-block-start" => :length, "website-grid-gap" => :length,
          "website-heading-2-line-height" => :line_height, "website-heading-color" => :color,
          "website-heading-font-family" => :font_family, "website-lead-font-weight" => :font_weight,
          "website-lead-line-height" => :line_height, "website-lead-max-width" => :length,
          "website-lockup-font-size" => :length, "website-lockup-gap" => :length,
          "website-lockup-rule-color" => :color, "website-lockup-rule-height" => :length,
          "website-main-padding-block-end" => :length, "website-masthead-height" => :length,
          "website-nav-current-bar-size" => :length, "website-nav-current-text-color" => :color,
          "website-nav-first-padding-inline-start" => :length, "website-nav-font-size" => :length,
          "website-nav-font-weight" => :font_weight, "website-nav-gap" => :length,
          "website-nav-item-height" => :length, "website-nav-line-height" => :line_height,
          "website-nav-padding-block" => :length, "website-nav-padding-inline" => :length,
          "website-note-inverse-icon-height" => :length, "website-page-lede-font-size" => :length,
          "website-page-lede-gap" => :length, "website-quick-tile-badge-icon-size" => :length,
          "website-quick-tile-badge-radius" => :length, "website-quick-tile-badge-size" => :length,
          "website-quick-tile-border-color" => :color, "website-quick-tile-chevron-color" => :color,
          "website-quick-tile-chevron-size" => :length, "website-quick-tile-column-min" => :length,
          "website-quick-tile-gap" => :length, "website-quick-tile-inner-gap" => :length,
          "website-quick-tile-label-color" => :color, "website-quick-tile-label-decoration" => :filter,
          "website-quick-tile-label-font-family" => :font_family, "website-quick-tile-label-font-size" => :length,
          "website-quick-tile-label-line-height" => :line_height, "website-quick-tile-min-height" => :length,
          "website-quick-tile-padding" => :length, "website-quick-tile-text-color" => :color,
          "website-quick-tile-text-font-size" => :length, "website-quick-tile-text-font-weight" => :font_weight,
          "website-quick-tile-text-gap" => :length, "website-row-gap" => :length,
          "website-row-gap-after-band" => :length, "website-signin-button-color" => :color,
          "website-signin-button-font-weight" => :font_weight, "website-signin-button-radius" => :length,
          "website-signin-card-gap" => :length, "website-signin-card-padding" => :length,
          "website-signin-heading-line-height" => :line_height, "website-signin-intro-font-size" => :length,
          "website-signin-intro-font-weight" => :font_weight, "website-signin-intro-gap" => :length,
          "website-signin-note-font-size" => :length, "website-signin-note-font-weight" => :font_weight,
          "website-signin-note-gap" => :length, "website-signin-note-padding" => :length,
          "website-signin-note-rule-width" => :length, "website-stack-gap" => :length,
          "website-table-cell-padding-inline" => :length, "website-table-head-font-family" => :font_family,
          "website-table-head-letter-spacing" => :length, "website-table-head-line-height" => :line_height,
          "website-table-title-color" => :color, "website-table-title-font-size" => :length,
          "website-table-title-font-weight" => :font_weight, "website-table-title-min-block-size" => :offset,
          "website-table-title-padding-inline" => :length, "website-tile-border-radius" => :length,
          "website-tile-gap" => :length, "website-tile-padding" => :length,
          "website-utility-background-color" => :color, "website-utility-gap" => :length,
          "website-utility-height" => :length
        }.freeze

        NOT_CARRIED = %w[
          website-account-button-plain website-account-ground website-account-task-badge-padding
          website-account-title-letter-spacing website-band-full-bleed website-footer-brand-column-width
          website-footer-one-ground website-footer-text website-header-one-ground website-nav-bar-bleed
          website-nav-current-shadow website-nav-item-display website-note-inverse-icon-shape
          website-quick-tile-align website-record-cards website-record-trail-offset website-utility-justify
        ].freeze

        # The thematiq names the roles are read from and written to. They are not vocabulary keys:
        # a file that names one of them in "vocabulary" is refused, so a value has one home.
        ROLE_NAMES = %w[
          color-primary color-primary-hover color-primary-light color-action color-action-hover color-link color-accent
          color-text color-text-muted color-border color-background-dark color-background color-background-hover
          color-border-dark border-radius border-radius-large font-family
        ].freeze

        # The keys the plugin draws on the page. Every other key is carried, not drawn.
        # It grows with each group the variable layer learns, see Variables::Generator::VOCABULARY.
        DRAWN = %w[
          component-textbox-border-color component-form-select-border-color component-textbox-hover-border-color
          component-textbox-invalid-border-color component-textbox-background-color component-textbox-disabled-background-color
          component-textbox-color component-textbox-disabled-color component-button-secondary-action-color
          component-button-secondary-action-hover-background-color component-button-secondary-action-border-color
          animation-quick animation-slow brand-stripe-color-1 brand-stripe-color-2 brand-stripe-color-3 brand-stripe-height
          brand-stripe-ratio-1 brand-stripe-ratio-2 brand-stripe-ratio-3 color-footer-background color-footer-text
          color-header-background color-header-text
          color-error color-success color-warning component-status-badge-error-background-color component-status-badge-error-color
          component-status-badge-info-background-color component-status-badge-success-background-color
          component-status-badge-success-color component-status-badge-warning-background-color component-status-badge-warning-color
          color-text-light component-separator-border-color color-focus-rgb color-focus border-radius-small border-radius-pill
          component-button-color component-button-border-color component-button-hover-background-color
          component-button-hover-border-color component-button-active-background-color component-button-disabled-background-color
          component-button-disabled-border-color color-error-hover component-button-error-color
          component-table-header-background-color component-table-header-color component-table-border-color
          component-table-row-hover-background-color component-content-surface-background-color component-table-header-font-weight
          component-navigation-active-background-color component-navigation-active-color component-navigation-badge-background-color
          component-navigation-badge-color component-heading-1-font-size component-heading-2-font-size component-heading-3-font-size
          component-heading-4-font-size component-heading-5-font-size component-heading-6-font-size body-font-family
        ].freeze

        module_function

        # @spec openspec/specs/design-tokens/spec.md#requirement-the-vocabulary-carries-thematiqs-fuller-set-of-values-light-and-dark
        def keys
          KINDS.keys
        end

        # Keys thematiq's catalogue carries whose values fit no kind the plugin can check: on switches, layout
        # keywords, shapes, calc() and shadows. A set that names one is still taken; the value is left out.
        # @spec openspec/specs/design-tokens/spec.md#requirement-the-vocabulary-carries-thematiqs-fuller-set-of-values-light-and-dark
        def not_carried
          NOT_CARRIED
        end

        # @spec openspec/specs/design-tokens/spec.md#requirement-the-vocabulary-carries-thematiqs-fuller-set-of-values-light-and-dark
        def kind(key)
          KINDS[key]
        end

        # @spec openspec/specs/design-tokens/spec.md#requirement-the-vocabulary-carries-thematiqs-fuller-set-of-values-light-and-dark
        def key?(key)
          KINDS.key?(key)
        end

        # The CSS name thematiq gives a key: "color-error" is "--nldesign-color-error".
        # @spec openspec/specs/design-tokens/spec.md#requirement-the-vocabulary-carries-thematiqs-fuller-set-of-values-light-and-dark
        def css_name(key)
          "#{PREFIX}#{key}"
        end

        # The key of a thematiq CSS name, or nil when the name is not in the vocabulary.
        # @spec openspec/specs/design-tokens/spec.md#requirement-the-vocabulary-carries-thematiqs-fuller-set-of-values-light-and-dark
        def key_of(css_name)
          return nil unless css_name.is_a?(String) && css_name.start_with?(PREFIX)

          key = css_name.delete_prefix(PREFIX)
          key?(key) ? key : nil
        end

        # @spec openspec/specs/design-tokens/spec.md#requirement-the-vocabulary-carries-thematiqs-fuller-set-of-values-light-and-dark
        def drawn?(key)
          DRAWN.include?(key)
        end
      end
    end
  end
end
