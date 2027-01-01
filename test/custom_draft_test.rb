# frozen_string_literal: true

require "test_helper"

class CustomDraftTest < Minitest::Test
  TokenSet = OpenProject::Thematiq::Tokens::TokenSet
  CustomDraft = OpenProject::Thematiq::CustomDraft
  Catalogue = OpenProject::Thematiq::Catalogue
  Store = OpenProject::Thematiq::Store

  def base
    @base ||= TokenSet.from_set({ "id" => "zuiddrecht", "name" => "Zuiddrecht",
                                  "tokens" => { "primary" => "#3669a5", "radius" => "8px", "accent" => "#cc0000" } })
  end

  def draft(overrides = {}, name = "House style")
    CustomDraft.new(base:, name:, overrides:)
  end

  # @spec openspec/specs/editor/spec.md#scenario-valid-overrides-win-over-the-base-and-invalid-ones-never-reach-it
  def test_valid_overrides_win_over_the_base
    d = draft("primary" => "#AA0055", "radius" => "12px", "font-family" => %("Fira Sans", sans-serif))

    assert d.valid?
    assert_equal({ "primary" => "#aa0055", "radius" => "12px", "font-family" => "'Fira Sans', sans-serif" }, d.overrides)
    assert_equal "#aa0055", d.token_set["primary"]
    assert_equal "#cc0000", d.token_set["accent"], "tokens without an override come from the base"
    assert_equal "custom", d.token_set.id
    assert_equal "House style", d.token_set.name
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_empty_fields_are_not_overrides
    d = draft("primary" => "", "radius" => "   ", "link" => nil)

    assert d.valid?
    assert_empty d.overrides
    assert_equal base.tokens, d.token_set.tokens
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_a_value_equal_to_the_base_is_not_an_override
    d = draft("primary" => "#3669A5", "radius" => "8px")

    assert_empty d.overrides
    refute d.overridden?("primary")
  end

  # @spec openspec/specs/editor/spec.md#scenario-valid-overrides-win-over-the-base-and-invalid-ones-never-reach-it
  def test_an_invalid_value_is_an_error_and_never_reaches_the_token_set
    d = draft("primary" => "red; } body { display:none", "radius" => "12px")

    refute d.valid?
    assert_equal %w[primary], d.errors
    assert d.error?("primary")
    assert_equal({ "radius" => "12px" }, d.overrides)
    assert_equal "#3669a5", d.token_set["primary"]
    assert_equal "red; } body { display:none", d.field_value("primary"), "the field shows what was typed, to correct it"
    assert_equal "12px", d.field_value("radius")
    assert_equal "", d.field_value("link")
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_every_hostile_value_in_every_token
    TokenSet::KINDS.each_key do |key|
      HOSTILE_VALUES.each do |value|
        d = draft(key => value)
        css = OpenProject::Thematiq::Variables::Generator.new(d.token_set).css

        refute d.overridden?(key), "#{key} took #{value.inspect}"
        refute_match(/[<>\\@]|url\(|expression|display|!important/i, css)
        assert_equal base.tokens, d.token_set.tokens
      end
    end
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_unknown_keys_and_wrong_shapes_are_ignored
    assert_empty draft("shadow" => "#fff", "evil } body {" => "#fff").overrides
    assert_empty CustomDraft.new(base:, name: "x", overrides: "primary=#fff").overrides
    assert_empty CustomDraft.new(base:, name: "x", overrides: nil).overrides
    assert_empty CustomDraft.new(base:, name: "x", overrides: [["primary", "#fff"]]).overrides
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_a_value_over_the_length_limit_is_an_error
    d = draft("font-family" => "Arial, " * 100)

    assert_equal %w[font-family], d.errors
    assert_operator d.field_value("font-family").length, :<=, CustomDraft::MAX_INPUT
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_the_name_is_required_and_cleaned
    assert_equal %w[name], draft({}, "").errors
    assert_equal %w[name], draft({}, nil).errors
    assert_equal %w[name], draft({}, "x" * 81).errors
    assert_equal "a b", draft({}, "a\nb").name
    assert_equal base.name, draft({}, "").token_set.name
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_definition_is_what_the_store_keeps
    assert_equal({ "name" => "House style", "based_on" => "zuiddrecht", "overrides" => { "radius" => "12px" } },
                 draft("radius" => "12px").definition)
  end

  # --- the store ---

  def catalogue
    @catalogue ||= Catalogue.from_document(
      { "version" => 1,
        "sets" => [{ "id" => "cunningham", "name" => "Cunningham", "tokens" => { "primary" => "#1a67a3" } },
                   base.to_set, { "id" => "custom", "name" => "Reserved", "tokens" => {} }] }
    )
  end

  def store(data = {})
    @backend = MemoryBackend.new(data)
    Store.new(backend: @backend, catalogue:)
  end

  # @spec openspec/specs/editor/spec.md#requirement-an-organisation-keeps-up-to-fifty-custom-design-systems-each-under-its-own-id
  def test_the_catalogue_cannot_take_the_custom_id
    assert_nil catalogue.find("custom")
    assert_equal 1, catalogue.skipped
  end

  # @spec openspec/specs/editor/spec.md#scenario-each-new-custom-design-system-gets-its-own-id
  def test_save_and_activate_the_custom_set
    s = store
    assert s.save_custom(CustomDraft.new(base: catalogue.find("zuiddrecht"), name: "House style", overrides: { "primary" => "#aa0055" }))

    assert_equal "cunningham", s.active_token_set.id, "saving does not apply"
    assert_equal "custom", s.activate("custom").id
    assert s.custom_active?
    assert_equal "#aa0055", s.active_token_set["primary"]
    assert_equal "8px", s.active_token_set["radius"], "the rest comes from the base"
    assert_equal "House style", s.active_token_set.name
  end

  # @spec openspec/specs/editor/spec.md#requirement-an-organisation-keeps-up-to-fifty-custom-design-systems-each-under-its-own-id
  def test_an_invalid_draft_is_not_stored
    s = store

    refute s.save_custom(CustomDraft.new(base: catalogue.default, name: "x", overrides: { "primary" => "url(x)" }))
    refute s.save_custom(CustomDraft.new(base: catalogue.default, name: "", overrides: {}))
    assert_nil s.custom_draft
    assert_empty @backend.data
  end

  # @spec openspec/specs/editor/spec.md#requirement-an-organisation-keeps-up-to-fifty-custom-design-systems-each-under-its-own-id
  def test_activate_custom_without_a_custom_set_does_nothing
    s = store("active_id" => "zuiddrecht")

    assert_nil s.activate("custom")
    assert_equal "zuiddrecht", s.active_token_set.id
  end

  # @spec openspec/specs/editor/spec.md#scenario-each-new-custom-design-system-gets-its-own-id
  def test_picking_a_catalogue_set_turns_the_custom_set_off_but_keeps_it
    s = store
    s.save_custom(CustomDraft.new(base: catalogue.default, name: "Mine", overrides: { "primary" => "#aa0055" }))
    s.activate("custom")
    s.activate("zuiddrecht")

    refute s.custom_active?
    assert_equal "zuiddrecht", s.active_token_set.id
    assert_equal "Mine", s.custom_draft.name
  end

  # @spec openspec/specs/editor/spec.md#scenario-each-new-custom-design-system-gets-its-own-id
  def test_delete_custom_falls_back_to_the_chosen_set
    s = store("active_id" => "zuiddrecht")
    s.save_custom(CustomDraft.new(base: catalogue.default, name: "Mine", overrides: {}))
    s.activate("custom")
    s.delete_custom

    assert_nil s.custom_draft
    assert_equal "zuiddrecht", s.active_token_set.id
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_stored_overrides_are_checked_again_on_the_way_out
    s = store("use_custom" => true,
              "custom" => { "name" => "Tampered", "based_on" => "zuiddrecht",
                            "overrides" => { "primary" => "red; } body { display:none", "radius" => "12px", "junk" => "x" } })

    assert_equal "#3669a5", s.active_token_set["primary"]
    assert_equal "12px", s.active_token_set["radius"]
  end

  # @spec openspec/specs/editor/spec.md#requirement-an-organisation-keeps-up-to-fifty-custom-design-systems-each-under-its-own-id
  def test_broken_stored_custom_sets_are_ignored
    [nil, "x", [], {}, { "name" => "x" }, { "name" => "x", "overrides" => "y" }, { "name" => "", "overrides" => {} },
     { "name" => 7, "overrides" => {} }].each do |custom|
      s = store("use_custom" => true, "custom" => custom, "active_id" => "zuiddrecht")

      assert_nil s.custom_draft, custom.inspect
      assert_equal "zuiddrecht", s.active_token_set.id
    end
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_a_custom_set_whose_base_left_the_catalogue_uses_the_default_as_base
    s = store("use_custom" => true, "custom" => { "name" => "Old", "based_on" => "gone", "overrides" => { "radius" => "12px" } })

    assert_equal "#1a67a3", s.active_token_set["primary"]
    assert_equal "12px", s.active_token_set["radius"]
  end

  # --- several custom design systems ---

  def new_draft(s, name, overrides = {})
    CustomDraft.new(base: catalogue.find("zuiddrecht"), name:, overrides:, id: s.next_custom_id)
  end

  # @spec openspec/specs/editor/spec.md#scenario-each-new-custom-design-system-gets-its-own-id
  def test_each_new_custom_design_system_gets_its_own_id_and_none_replaces_another
    s = store
    first = new_draft(s, "First", { "primary" => "#aa0055" })
    assert s.save_custom(first)
    second = new_draft(s, "Second", { "primary" => "#00aa55" })
    assert s.save_custom(second)

    assert_equal %w[custom custom-2], [first.id, second.id]
    assert_equal %w[First Second], s.custom_drafts.map(&:name)
    assert_equal "#aa0055", s.custom_set("custom")["primary"]
    assert_equal "#00aa55", s.custom_set("custom-2")["primary"]
    assert_equal "custom-3", s.next_custom_id
  end

  # First full test, finding 10: the picker's search never looked at custom design systems.
  # @spec openspec/specs/editor/spec.md#requirement-an-organisation-keeps-up-to-fifty-custom-design-systems-each-under-its-own-id
  def test_a_search_finds_custom_design_systems_by_name_and_id_like_the_catalogue
    s = store
    assert s.save_custom(new_draft(s, "E2E House style"))
    assert s.save_custom(new_draft(s, "Night blue"))

    assert_equal ["E2E House style", "Night blue"], s.custom_drafts.map(&:name)
    assert_equal ["E2E House style", "Night blue"], s.custom_drafts("").map(&:name)
    assert_equal ["E2E House style"], s.custom_drafts("e2e").map(&:name)
    assert_equal ["E2E House style"], s.custom_drafts("style HOUSE").map(&:name), "every word, in any order, any case"
    assert_equal ["Night blue"], s.custom_drafts("custom-2").map(&:name), "the id counts too"
    assert_empty s.custom_drafts("zuiddrecht"), "the name of the base is not searched"
    assert_empty s.custom_drafts("<script>")
  end

  # @spec openspec/specs/editor/spec.md#requirement-an-organisation-keeps-up-to-fifty-custom-design-systems-each-under-its-own-id
  def test_saving_under_an_existing_id_changes_that_one_only
    s = store
    s.save_custom(new_draft(s, "First", { "primary" => "#aa0055" }))
    s.save_custom(new_draft(s, "Second", { "primary" => "#00aa55" }))
    assert s.save_custom(CustomDraft.new(base: catalogue.default, name: "Second, changed", overrides: {}, id: "custom-2"))

    assert_equal ["First", "Second, changed"], s.custom_drafts.map(&:name)
    assert_equal "#aa0055", s.custom_set("custom")["primary"]
  end

  # @spec openspec/specs/editor/spec.md#requirement-an-organisation-keeps-up-to-fifty-custom-design-systems-each-under-its-own-id
  def test_activate_one_of_several_and_delete_it
    s = store("active_id" => "zuiddrecht")
    s.save_custom(new_draft(s, "First", { "primary" => "#aa0055" }))
    s.save_custom(new_draft(s, "Second", { "primary" => "#00aa55" }))

    assert_equal "custom-2", s.activate("custom-2").id
    assert_equal "custom-2", s.active_custom_id
    assert_equal "#00aa55", s.active_token_set["primary"]

    s.delete_custom("custom")
    assert_equal "custom-2", s.active_custom_id, "deleting another one leaves the active one alone"
    s.delete_custom("custom-2")
    assert_nil s.active_custom_id
    assert_equal "zuiddrecht", s.active_token_set.id
    assert_equal "custom", s.next_custom_id, "a freed id is used again"
  end

  # @spec openspec/specs/editor/spec.md#requirement-an-organisation-keeps-up-to-fifty-custom-design-systems-each-under-its-own-id
  def test_the_limit
    s = store
    Store::MAX_CUSTOMS.times { |i| assert s.save_custom(new_draft(s, "Set #{i}")) }

    assert_nil s.next_custom_id
    refute s.save_custom(CustomDraft.new(base: catalogue.default, name: "One more", overrides: {}, id: "custom-9999"))
    assert s.save_custom(CustomDraft.new(base: catalogue.default, name: "Changed", overrides: {}, id: "custom-2")), "changing an existing one still works"
    assert_equal Store::MAX_CUSTOMS, s.custom_drafts.size
  end

  # @spec openspec/specs/editor/spec.md#requirement-an-organisation-keeps-up-to-fifty-custom-design-systems-each-under-its-own-id
  def test_the_shape_of_the_version_with_one_custom_set_still_reads_and_moves_on_the_first_write
    s = store("use_custom" => true, "custom" => { "name" => "Old one", "based_on" => "zuiddrecht", "overrides" => { "radius" => "12px" } })

    assert_equal "custom", s.active_custom_id
    assert_equal "12px", s.active_token_set["radius"]
    assert_equal "custom-2", s.next_custom_id

    s.save_custom(new_draft(s, "New one"))
    assert_equal ["New one", "Old one"], s.custom_drafts.map(&:name)
    assert_nil @backend.data["custom"]
    assert_equal %w[custom custom-2], @backend.data["customs"].keys
    assert_equal "custom", s.active_custom_id, "the old one stays active"
  end

  # @spec openspec/specs/editor/spec.md#requirement-an-organisation-keeps-up-to-fifty-custom-design-systems-each-under-its-own-id
  def test_ids_from_outside_are_not_taken_as_they_are
    assert_equal "custom", CustomDraft.new(base:, name: "x", overrides: {}, id: "../../etc").id
    assert_equal "custom", CustomDraft.new(base:, name: "x", overrides: {}, id: "cunningham").id
    assert_equal "custom", CustomDraft.new(base:, name: "x", overrides: {}, id: nil).id
    assert_equal "custom-12", CustomDraft.new(base:, name: "x", overrides: {}, id: "custom-12").id

    s = store("customs" => { "evil } body {" => { "name" => "x", "overrides" => {} }, "custom-2" => { "name" => "ok", "overrides" => {} } })
    assert_equal %w[custom-2], s.custom_drafts.map(&:id)
    assert_nil s.custom_set("evil } body {")
    assert_nil s.custom_set(nil)
    assert_nil s.activate(["custom-2"])
  end

  # @spec openspec/specs/editor/spec.md#requirement-an-organisation-keeps-up-to-fifty-custom-design-systems-each-under-its-own-id
  def test_the_catalogue_cannot_take_any_custom_id
    c = Catalogue.from_document({ "version" => 1, "sets" => [{ "id" => "custom-2", "name" => "x", "tokens" => {} }, { "id" => "customer", "name" => "ok", "tokens" => {} }] })

    assert_equal %w[customer], c.sets.map(&:id)
  end

  # --- an imported set keeps the logo of the set it came from ---

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_a_draft_with_a_logo_reference_shows_that_logo_and_stores_it
    draft = CustomDraft.new(base: catalogue.default, name: "Moved", overrides: {}, logo: { "file" => "zuiddrecht.svg", "inverse_file" => "zuiddrecht-dark.svg" })

    assert_equal "zuiddrecht.svg", draft.token_set.logo_file
    assert_equal "zuiddrecht-dark.svg", draft.token_set.logo_inverse_file
    assert_equal({ "file" => "zuiddrecht.svg", "inverse_file" => "zuiddrecht-dark.svg" }, draft.definition["logo"])

    s = store
    s.save_custom(draft)
    assert_equal "zuiddrecht-dark.svg", s.custom_set("custom").logo_inverse_file
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_a_hostile_logo_reference_is_dropped_and_the_base_logo_stays
    draft = CustomDraft.new(base:, name: "Moved", overrides: {}, logo: { "file" => "../../etc/passwd", "inverse_file" => "https://evil.example/x.svg" })

    assert_nil draft.definition["logo"]
    assert_nil draft.token_set.logo_file, "the base in this test has no logo either"
    assert_nil CustomDraft.new(base:, name: "x", overrides: {}, logo: "zuiddrecht.svg").definition["logo"]
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_export_then_import_keeps_the_logo_reference
    require "open_project/thematiq/transfer"
    zuiddrecht = OpenProject::Thematiq::Catalogue.bundled.find("zuiddrecht")
    imported = OpenProject::Thematiq::Transfer.import(OpenProject::Thematiq::Transfer.export(zuiddrecht))
    draft = CustomDraft.new(base: OpenProject::Thematiq::Catalogue.bundled.default, name: imported.name, overrides: imported.tokens,
                            logo: { "file" => imported.logo_file, "inverse_file" => imported.logo_inverse_file })

    assert_equal "/thematiq/logos/zuiddrecht-dark.svg", OpenProject::Thematiq::Assets.bundled.logo_url(draft.token_set)
    assert_equal zuiddrecht.tokens, draft.token_set.tokens
  end
  # --- dark values from the editor's dark fields ---

  def dark_base
    @dark_base ||= TokenSet.from_set({ "id" => "night", "name" => "Night", "tokens" => { "primary" => "#3669a5" },
                                       "dark" => { "tokens" => { "primary" => "#8fb8e6" } } })
  end

  # @spec openspec/specs/editor/spec.md#scenario-a-dark-value-from-the-editor-is-kept-or-is-an-error-of-its-own
  def test_a_dark_value_from_the_editor_is_kept_and_reaches_the_dark_block
    d = CustomDraft.new(base: dark_base, name: "x", overrides: {}, dark: { "primary" => "#123456", "link" => "" },
                        dark_vocabulary: { "color-error" => "#ff8080" })

    assert d.valid?
    assert_equal({ "primary" => "#123456" }, d.dark)
    assert_equal({ "color-error" => "#ff8080" }, d.dark_vocabulary)
    assert d.dark_overridden?("primary")
    refute d.dark_overridden?("link")
    assert_equal "#123456", d.token_set.dark_tokens["primary"]
    assert_equal "#ff8080", d.token_set.dark_vocabulary["color-error"]
    assert_equal({ "primary" => "#123456" }, d.definition["dark"])
    assert_equal 2, d.changed_count, "a dark value counts as a value that differs"
  end

  # @spec openspec/specs/editor/spec.md#scenario-a-dark-value-from-the-editor-is-kept-or-is-an-error-of-its-own
  def test_an_empty_dark_field_keeps_the_dark_value_of_the_base_and_nothing_is_derived
    d = CustomDraft.new(base: dark_base, name: "x", overrides: { "primary" => "#aa0000" }, dark: { "primary" => " " })

    assert d.valid?
    assert_empty d.dark
    assert_equal "#8fb8e6", d.token_set.dark_tokens["primary"]
    assert_equal "#8fb8e6", d.base_dark("primary")
    assert_nil d.base_dark("link"), "the base has none: OpenProject's own dark colour stays"
    assert_nil d.token_set.dark_tokens["link"]
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_a_dark_value_equal_to_the_base_is_not_an_override
    assert_empty CustomDraft.new(base: dark_base, name: "x", overrides: {}, dark: { "primary" => "#8FB8E6" }).dark
  end

  # @spec openspec/specs/editor/spec.md#scenario-a-dark-value-from-the-editor-is-kept-or-is-an-error-of-its-own
  def test_a_bad_dark_value_is_an_error_of_its_own_and_comes_back_into_its_field
    HOSTILE_VALUES.grep(String).reject { |value| value.strip.empty? }.each do |value|
      d = CustomDraft.new(base: dark_base, name: "x", overrides: {}, dark: { "primary" => value }, dark_errors: true)

      refute d.valid?, value
      assert d.error?("dark.primary"), value
      refute d.error?("primary"), value
      assert_empty d.dark, value
      assert_equal "#8fb8e6", d.token_set.dark_tokens["primary"], value
      assert_equal value[0, CustomDraft::MAX_INPUT], d.dark_field_value("primary"), value
    end
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_without_the_editor_a_bad_dark_value_is_left_out_as_before
    d = CustomDraft.new(base: dark_base, name: "x", overrides: {}, dark: { "primary" => "red; } body {" })

    assert d.valid?
    assert_empty d.dark
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_the_dark_field_value
    d = CustomDraft.new(base: dark_base, name: "x", overrides: {}, dark: { "primary" => "#123456" })

    assert_equal "#123456", d.dark_field_value("primary")
    assert_equal "", d.dark_field_value("link")
  end
  # --- the primary lock ---

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_the_lock_puts_the_main_button_on_the_primary_colour_and_keeps_the_typed_action
    d = CustomDraft.new(base:, name: "x", overrides: { "primary" => "#aa0055", "action" => "#00aa55" }, lock_primary: true)

    assert_equal "#aa0055", d.token_set["action"]
    assert_equal d.token_set["primary-deep"], d.token_set["action-deep"]
    assert_equal "#00aa55", d.overrides["action"], "the typed value is kept for when the lock is off"
    assert d.definition["lock_primary"]
    refute CustomDraft.new(base:, name: "x", overrides: {}).definition.key?("lock_primary")
    assert_equal "#00aa55", CustomDraft.new(base:, name: "x", overrides: { "action" => "#00aa55" }).token_set["action"]
  end

  # @spec openspec/specs/editor/spec.md#requirement-a-custom-design-system-is-a-base-with-checked-overrides
  def test_the_lock_survives_the_store_and_only_true_turns_it_on
    s = store
    assert s.save_custom(CustomDraft.new(base: s.catalogue.default, name: "Locked", overrides: { "primary" => "#aa0055" }, lock_primary: true))
    assert s.custom_draft.lock_primary?
    assert_equal "#aa0055", s.custom_set["action"]
    refute CustomDraft.new(base:, name: "x", overrides: {}, lock_primary: "1").lock_primary?
  end
end
