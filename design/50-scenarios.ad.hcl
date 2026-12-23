# Acceptance and change scenarios.
#
# Sources: RFC 0001 section 5.3, RFC 0004 section 5.3, RFC 0005 section 5,
# RFC 0006 section 5.4, RFC 0007 section 6.9, selected rows of RFC 0007
# section 5.2, RFC 0010 section 5, and RFC 0011 section 5. These are
# acceptance procedures. A declaration here does not state that a run occurred
# or passed. Rows about JSON import and export and about `migrate` are outside
# the design boundary and are not translated. From RFC 0007 section 5.2, only
# rows that cover a leaf requirement without another covering scenario are
# translated.

# ---------------------------------------------------------------------------
# RFC 0001 section 5.3
# ---------------------------------------------------------------------------

scenario "fields_list_and_field_block" {
  kind        = "failure"
  verifies    = [fr.typed_integrity.criterion.fields_list_binds_types]
  vary        = [dp.qualified_namespace]
  steps       = ["Write `fields = [field_type.clinic.pet_id]` on a screen and read the field in the IR.", "Add a `field` block with the label `pet_id` to the same screen.", "Run `emhcl validate`."]
  description = "The list entry gives the field `pet_id` with the type `field_type.clinic.pet_id`. The repeated name is `EM002`."
  cites       = [source.rfc_0001, source.spec]
}

# ---------------------------------------------------------------------------
# RFC 0004 section 5.3
# ---------------------------------------------------------------------------

scenario "add_same_short_name_type" {
  kind              = "change"
  verifies          = [fr.typed_integrity.criterion.stable_bindings]
  vary              = [dp.qualified_namespace]
  expect_unaffected = [fr.board_story, fr.chapter_grouping, fr.pattern_behavior]
  steps             = ["Add the field type `billing.pet_id` to the complete example of RFC 0004.", "Compare every existing type binding with the binding before the change."]
  description       = "Every existing type binding stays identical."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "missing_field_type" {
  kind        = "failure"
  verifies    = [fr.typed_integrity.criterion.explicit_types]
  vary        = [dp.qualified_namespace]
  steps       = ["Remove `type` from a field or a nested subfield.", "Run `emhcl validate` under each profile."]
  description = "`EM009` in every profile. No inferred type."
  cites       = source.rfc_0004
}

scenario "changed_builtin_type" {
  kind              = "failure"
  verifies          = [fr.typed_integrity.criterion.conforming_examples]
  vary              = [dp.qualified_namespace]
  expect_unaffected = [fr.board_story, fr.chapter_grouping, fr.literal_titles]
  steps             = ["Change the built-in type of a `field_type` that an example uses.", "Run `emhcl validate` and compare the board, the memberships, the flow, the scenarios, and the titles."]
  description       = "`EM010` at the example. Board, memberships, flow, scenarios, and titles match."
  cites             = source.rfc_0004
}

scenario "rename_workflow_with_repair" {
  kind              = "change"
  verifies          = [fr.typed_integrity.criterion.exact_resolution]
  vary              = [dp.qualified_namespace]
  expect_unaffected = [fr.chapter_grouping, fr.workshop_records]
  steps             = ["Rename a workflow and repair every reference to it.", "Compare the board position, the chapter membership, and the hotspot attachment."]
  description       = "Board position, chapter membership, and hotspot attachment stay the same. Only the identity changes."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "unresolved_event_target" {
  kind        = "failure"
  verifies    = [fr.typed_integrity.criterion.exact_resolution, fr.policy_isolation.criterion.core_unchanged]
  vary        = [dp.qualified_namespace]
  steps       = ["Introduce an unresolved event target.", "Load the model under each profile."]
  description = "No core IR. A profile cannot make a broken reference valid."
  cites       = source.rfc_0004
}

scenario "reverse_board" {
  kind              = "change"
  verifies          = [fr.board_story.criterion.sequence_equals_list, fr.board_story.criterion.board_edit_isolated]
  vary              = [dp.board_list]
  expect_affected   = [fr.board_story]
  expect_unaffected = [fr.chapter_grouping, fr.typed_integrity, fr.literal_titles, fr.pattern_behavior]
  steps             = ["Reverse `board.workflows`.", "Compare the story order, the edges, the chapter sets, the fields, the titles, and the scenarios."]
  description       = "Workflow order reverses. Edges, chapter sets, fields, titles, and scenarios match."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "remove_board_entry" {
  kind              = "change"
  verifies          = [fr.board_story.criterion.sequence_equals_list]
  vary              = [dp.board_list]
  expect_affected   = [fr.board_story]
  expect_unaffected = [fr.chapter_grouping, fr.pattern_behavior]
  steps             = ["Remove a workflow from the board.", "Read the off-board set of the IR and the diagnostics."]
  description       = "The workflow moves to the off-board set. No diagnostic. Everything else matches."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "repeat_board_entry" {
  kind        = "failure"
  verifies    = [fr.board_story.criterion.sequence_equals_list]
  vary        = [dp.board_list]
  steps       = ["List one workflow twice in `board.workflows`.", "Run `emhcl validate`."]
  description = "`EM016`, with no fallback order."
  cites       = source.rfc_0004
}

scenario "unknown_board_entry" {
  kind        = "failure"
  verifies    = [fr.typed_integrity.criterion.exact_resolution]
  vary        = [dp.board_list]
  steps       = ["Add an unknown workflow to the board.", "Run `emhcl validate`."]
  description = "A reference error, not a synthesized workflow."
  cites       = source.rfc_0004
}

scenario "two_or_no_boards" {
  kind        = "failure"
  verifies    = [fr.board_story.criterion.sequence_equals_list]
  vary        = [dp.board_list]
  steps       = ["Declare two `board` blocks with the same list.", "Remove both `board` blocks.", "Run `emhcl validate` after each step."]
  description = "`EM015` in both cases, even when the two lists match."
  cites       = source.rfc_0004
}

scenario "empty_board" {
  kind            = "change"
  verifies        = [fr.board_story.criterion.sequence_equals_list]
  vary            = [dp.board_list]
  expect_affected = [fr.board_story]
  steps           = ["Set `board.workflows = []` in a model with workflows.", "Load the model."]
  description     = "Accepted core model. Every workflow is off-board."
  under           = context.accepted_edits
  cites           = source.rfc_0004
}

scenario "reverse_chapter_list" {
  kind              = "change"
  verifies          = [fr.chapter_grouping.criterion.membership_edit_isolated]
  vary              = [dp.chapter_membership]
  expect_unaffected = [fr.chapter_grouping, fr.board_story, fr.pattern_behavior]
  steps             = ["Reverse the list of a chapter.", "Compare the normalized membership, the board order, and the behavior."]
  description       = "Normalized membership, board order, and behavior match."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "add_chapter_member" {
  kind              = "change"
  verifies          = [fr.chapter_grouping.criterion.membership_edit_isolated]
  vary              = [dp.chapter_membership]
  expect_affected   = [fr.chapter_grouping]
  expect_unaffected = [fr.board_story]
  steps             = ["Add the directory workflow to the chapter.", "Compare the IR with the IR before the edit."]
  description       = "Only chapter membership changes."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "remove_all_chapters" {
  kind              = "change"
  verifies          = [fr.chapter_grouping.criterion.membership_edit_isolated]
  vary              = [dp.chapter_membership]
  expect_affected   = [fr.chapter_grouping]
  expect_unaffected = [fr.board_story, fr.pattern_behavior]
  steps             = ["Remove all chapters.", "Compare the board and the behavior, and read the diagnostics."]
  description       = "Board and behavior match. No `EM407`."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "off_board_workflow_in_chapter" {
  kind              = "change"
  verifies          = [fr.chapter_grouping.criterion.membership_edit_isolated]
  vary              = [dp.chapter_membership]
  expect_unaffected = [fr.board_story]
  steps             = ["Put an off-board workflow in a chapter.", "Load the model."]
  description       = "Accepted. The board stays the same."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "actor_only_member_file" {
  kind              = "change"
  verifies          = [fr.file_layout.criterion.layout_preserves_model]
  vary              = [dp.file_union]
  expect_unaffected = [fr.board_story, fr.chapter_grouping]
  steps             = ["Add a member file that holds only one `actor`.", "Compare the IR and the diagnostics."]
  description       = "Only the actor collection changes. No chapter or board diagnostic appears."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "split_merge_rename_files" {
  kind              = "change"
  verifies          = [fr.file_layout.criterion.layout_preserves_model, fr.determinism.criterion.layout_independent_ir, fr.ordered_ir.criterion.identical_order]
  vary              = [dp.file_union]
  expect_unaffected = [fr.board_story, fr.chapter_grouping, fr.typed_integrity, fr.ordered_ir]
  steps             = ["Split, merge, or rename member files without an edit of blocks.", "Compare the semantic content and the set of diagnostic codes and severities."]
  description       = "Semantic content and the set of diagnostic codes and severities match. Source locations can differ."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "chapters_in_separate_files" {
  kind              = "change"
  verifies          = [fr.file_layout.criterion.layout_preserves_model]
  vary              = [dp.file_union]
  expect_unaffected = [fr.chapter_grouping]
  steps             = ["Move each chapter into its own member file.", "Run `emhcl validate`."]
  description       = "No `EM013`. Duplicate membership still gives `EM014`."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "hidden_member_file" {
  kind        = "failure"
  verifies    = []
  vary        = [dp.file_union]
  steps       = ["Rename a member file so that its name starts with a dot, or move it to a subfolder.", "Run `emhcl validate`."]
  description = "Discovery changes. Missing declarations give ordinary errors. No independence claim applies, because the edit is outside the range."
  cites       = source.rfc_0004
}

scenario "profile_switch_with_open_hotspot" {
  kind              = "change"
  verifies          = [fr.team_policy.criterion.profile_edit_isolated, fr.signal_severity.criterion.profile_severity, fr.policy_isolation.criterion.core_unchanged]
  vary              = [dp.profile_policy]
  expect_affected   = [fr.signal_severity]
  expect_unaffected = [fr.policy_isolation, fr.typed_integrity, fr.pattern_behavior, fr.workshop_records]
  steps             = ["Add an open hotspot.", "Load the model under `workshop`, `valid`, and `strict`.", "Compare the core IR and the `EM406` severity of each load."]
  description       = "Identical core IR each time. `EM406` changes severity and policy acceptance only."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "change_title" {
  kind              = "change"
  verifies          = [fr.literal_titles.criterion.title_edit_isolated]
  vary              = [dp.optional_titles]
  expect_affected   = [fr.literal_titles]
  expect_unaffected = [fr.typed_integrity, fr.board_story]
  steps             = ["Change a title.", "Compare the IR."]
  description       = "Only optional display text changes."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "remove_title" {
  kind            = "change"
  verifies        = [fr.literal_titles.criterion.no_derived_title]
  vary            = [dp.optional_titles]
  expect_affected = [fr.literal_titles]
  steps           = ["Remove a title.", "Read the title in the IR."]
  description     = "The IR has no title. No title-cased default."
  under           = context.accepted_edits
  cites           = source.rfc_0004
}

scenario "new_workflow_off_board" {
  kind              = "change"
  verifies          = [fr.board_story.criterion.sequence_equals_list]
  vary              = [dp.pattern_grammar]
  expect_unaffected = [fr.board_story]
  steps             = ["Declare a new workflow without an edit of the board.", "Compare the story sequence."]
  description       = "The story sequence stays the same. The new workflow is off-board."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "add_scenario_to_workflow" {
  kind              = "change"
  verifies          = [fr.canonical_edges.criterion.canonical_spelling, fr.allowed_elements.criterion.element_allowed]
  vary              = [dp.pattern_grammar]
  expect_unaffected = [fr.canonical_edges, fr.allowed_elements]
  steps             = ["Add a scenario to a workflow.", "Compare the edges and the element sets."]
  description       = "Edges and element sets match."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "add_edge_between_elements" {
  kind              = "change"
  verifies          = [fr.scenario_fit.criterion.steps_fit_pattern]
  vary              = [dp.pattern_grammar]
  expect_unaffected = [fr.scenario_fit]
  steps             = ["Add an edge between existing elements.", "Run `emhcl validate` and compare scenario results."]
  description       = "Existing scenarios keep their validity."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "change_workflow_keyword" {
  kind            = "failure"
  verifies        = [fr.pattern_behavior.criterion.invalid_behavior_fails]
  vary            = [dp.pattern_grammar]
  expect_affected = [fr.pattern_behavior, fr.allowed_elements]
  steps           = ["Change a `state_change` keyword to `state_view` and keep its command.", "Run `emhcl validate`."]
  description     = "A pattern error for the command. The parent control changed, so the validator checks its children again."
  cites           = source.rfc_0004
}

scenario "state_view_scenario_with_when" {
  kind        = "failure"
  verifies    = [fr.state_view_scenarios.criterion.state_view_shape]
  vary        = [dp.pattern_grammar]
  steps       = ["Add a `when` step to a `state_view` scenario.", "Run `emhcl validate`."]
  description = "The existing scenario rule rejects it."
  cites       = source.rfc_0004
}

scenario "translation_block" {
  kind        = "failure"
  verifies    = [fr.pattern_behavior.criterion.valid_pattern_instance]
  vary        = [dp.pattern_grammar]
  steps       = ["Declare a `translation` block.", "Run `emhcl validate`."]
  description = "The unsupported-block diagnostic `EM000`."
  cites       = [source.rfc_0004, source.spec]
}

scenario "external_flag_on_consumed_context" {
  kind              = "change"
  verifies          = [fr.contract_origin.criterion.single_origin_statement]
  vary              = [dp.external_flag]
  expect_affected   = [fr.contract_origin]
  expect_unaffected = [fr.pattern_behavior]
  steps             = ["Set `external = true` on a context that an automation consumes.", "Run `emhcl validate` and read the boundary marks in the IR."]
  description       = "The automation stays valid. Only the boundary marks on its edges from that context change."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "external_flag_off_provider" {
  kind              = "change"
  verifies          = [fr.contract_origin.criterion.single_origin_statement]
  vary              = [dp.external_flag]
  expect_affected   = [fr.contract_origin]
  expect_unaffected = [fr.pattern_behavior]
  steps             = ["Set `external = false` on the provider context of the example in RFC 0004 section 2.7.", "Run `emhcl validate` and read the boundary marks."]
  description       = "The workflow stays valid. The derived translation view no longer applies."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "format_twice" {
  kind              = "change"
  verifies          = [fr.determinism.criterion.idempotent_format, fr.determinism.criterion.format_keeps_ir, fr.stable_formatting.criterion.two_passes_match, fr.stable_formatting.criterion.no_ir_change]
  vary              = [dp.canonical_order]
  expect_unaffected = [fr.ordered_ir]
  steps             = ["Run `emhcl fmt -w` on a file twice.", "Compare the bytes of the two outputs.", "Load the model before and after the formatting and compare the IR."]
  description       = "The second output is identical. The normalized model matches the first load."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "workshop_status_change" {
  kind              = "change"
  verifies          = [fr.workshop_records.criterion.no_behavior_effect]
  vary              = [dp.workshop_record_blocks]
  expect_affected   = [fr.workshop_records]
  expect_unaffected = [fr.board_story, fr.chapter_grouping, fr.pattern_behavior]
  steps             = ["Change a workflow status or the attributes of an actor.", "Compare the edges, the scenarios, the board, and the memberships."]
  description       = "Edges, scenarios, board, and memberships match."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

# ---------------------------------------------------------------------------
# RFC 0005 section 5 (automation scenarios)
# ---------------------------------------------------------------------------

scenario "action_form_unchanged" {
  kind              = "operational"
  verifies          = [fr.automation_action_scenarios.criterion.action_targets_legal]
  expect_unaffected = [fr.automation_action_scenarios]
  steps             = ["Validate an automation scenario with one `when` step."]
  description       = "The action form rules apply. The view form does not change them."
  cites             = source.rfc_0005
}

scenario "view_form_local_read_model" {
  kind        = "operational"
  verifies    = [fr.automation_view_scenarios.criterion.list_content_targets_legal]
  steps       = ["Validate an automation scenario with no `when` step, event `given` steps, and a `then` step with a read model of the same automation."]
  description = "A valid view form scenario."
  cites       = source.rfc_0005
}

scenario "view_form_error_then" {
  kind        = "operational"
  verifies    = [fr.automation_view_scenarios.criterion.list_content_targets_legal]
  steps       = ["Validate an automation scenario with no `when` step, event `given` steps, and a `then` step with an error."]
  description = "A valid view form scenario."
  cites       = source.rfc_0005
}

scenario "view_form_without_given" {
  kind        = "failure"
  verifies    = [fr.empty_view_history.criterion.missing_given_fails]
  steps       = ["Validate an automation scenario with no `when` step, no `given` step, and no `empty_history`."]
  description = "`EM301`."
  cites       = [source.rfc_0005, source.spec]
}

scenario "view_form_given_read_model" {
  kind        = "failure"
  verifies    = [fr.automation_view_scenarios.criterion.list_content_targets_legal]
  steps       = ["Validate an automation scenario with no `when` step and a `given` step with a read model."]
  description = "`EM303`. A view form `given` step names an event."
  cites       = source.rfc_0005
}

scenario "view_form_then_event" {
  kind        = "failure"
  verifies    = [fr.automation_view_scenarios.criterion.list_content_targets_legal]
  steps       = ["Validate an automation scenario with no `when` step and a `then` step with an event."]
  description = "`EM303`. A view form `then` step names a read model or an error."
  cites       = source.rfc_0005
}

scenario "view_form_foreign_read_model" {
  kind        = "failure"
  verifies    = [fr.automation_view_scenarios.criterion.list_content_targets_legal]
  steps       = ["Validate a view form scenario whose `then` step names `readmodel.<workflow>.<id>` of another workflow."]
  description = "`EM101`."
  cites       = [source.rfc_0005, source.spec]
}

scenario "two_when_steps" {
  kind        = "failure"
  verifies    = [fr.automation_action_scenarios.criterion.action_targets_legal]
  steps       = ["Validate an automation scenario with two `when` steps."]
  description = "`EM301`, as in v0.5.0."
  cites       = source.rfc_0005
}

scenario "action_form_then_read_model" {
  kind        = "failure"
  verifies    = [fr.automation_action_scenarios.criterion.action_targets_legal]
  steps       = ["Validate an action form scenario with a `then` step with a read model."]
  description = "`EM303`, as in v0.5.0."
  cites       = source.rfc_0005
}

scenario "v050_models_unchanged" {
  kind        = "operational"
  verifies    = [fr.automation_action_scenarios.criterion.action_targets_legal]
  steps       = ["Validate every valid v0.5.0 model under v0.6.0 rules.", "Compare the diagnostics with the v0.5.0 diagnostics."]
  description = "Each model stays valid, with the same diagnostics."
  cites       = source.rfc_0005
}

# ---------------------------------------------------------------------------
# RFC 0006 section 5.4 (API screens)
# ---------------------------------------------------------------------------

scenario "screen_without_kind" {
  kind        = "operational"
  verifies    = [fr.interface_form.criterion.form_in_ir]
  steps       = ["Load a model with a screen that has no `kind`.", "Read `screen_kind` in the IR."]
  description = "Valid. The IR has `screen_kind = \"ui\"`."
  cites       = source.rfc_0006
}

scenario "api_screen_kind" {
  kind        = "operational"
  verifies    = [fr.interface_form.criterion.form_in_ir]
  steps       = ["Load a model with a screen that has `kind = \"api\"`.", "Read `screen_kind` in the IR."]
  description = "Valid. The IR has `screen_kind = \"api\"`."
  cites       = source.rfc_0006
}

scenario "ui_screen_kind_explicit" {
  kind        = "operational"
  verifies    = [fr.interface_form.criterion.form_in_ir]
  steps       = ["Load a model with a screen that has `kind = \"ui\"`.", "Compare the IR with the IR of the same screen without `kind`."]
  description = "Valid. The IR is the same as for a screen without `kind`."
  cites       = source.rfc_0006
}

scenario "unknown_screen_kind" {
  kind        = "failure"
  verifies    = [fr.interface_form.criterion.form_in_ir]
  vary        = [dp.screen_kind]
  steps       = ["Set `kind = \"rest\"` on a screen.", "Set `kind = true` on a screen.", "Set `kind` on a `command`, a `readmodel`, or a `processor`.", "Run `emhcl validate` after each step."]
  description = "`EM008` for the unknown string. `EM007` for the Boolean value. `EM000` for `kind` on another block."
  cites       = source.rfc_0006
}

scenario "api_screen_two_commands" {
  kind        = "operational"
  verifies    = [fr.command_issuer.criterion.one_issuer]
  steps       = ["Load an API screen with two commands in `to`.", "Read the judgment signals."]
  description = "`EM401`, as for a user interface screen."
  cites       = source.rfc_0006
}

scenario "command_with_endpoint_only" {
  kind            = "change"
  verifies        = [fr.missing_issuer_report.criterion.reports_missing_issuer]
  vary            = [dp.issuer_signal_rule]
  expect_affected = [fr.missing_issuer_report]
  steps           = ["Load a command whose only reason is `api_endpoint`.", "Read the judgment signals under `valid` and `strict`."]
  description     = "`EM404`: a warning in `valid` and an error in `strict`."
  cites           = [source.rfc_0006, source.spec]
}

scenario "command_with_screen_edge" {
  kind        = "operational"
  verifies    = [fr.missing_issuer_report.criterion.reports_missing_issuer, fr.command_issuer.criterion.one_issuer]
  steps       = ["Load a command with an incoming edge from a screen, and with `api_endpoint`.", "Read the judgment signals."]
  description = "No `EM404`."
  cites       = source.rfc_0006
}

scenario "command_with_external_trigger" {
  kind        = "operational"
  verifies    = [fr.missing_issuer_report.criterion.reports_missing_issuer]
  steps       = ["Load a command with `external_trigger = true` and no incoming edge.", "Read the judgment signals."]
  description = "No `EM404`, as in v0.6.0."
  cites       = source.rfc_0006
}

scenario "format_screen_kind" {
  kind        = "operational"
  verifies    = [fr.stable_formatting.criterion.two_passes_match]
  steps       = ["Run `emhcl fmt` on a screen without `kind` and on a screen with `kind`.", "Run `emhcl fmt` again and compare the bytes."]
  description = "No `kind` appears in the output of the screen without `kind`. `kind` sorts first in the semantic group. The output is idempotent."
  cites       = source.rfc_0006
}

scenario "v060_models_core_validity" {
  kind        = "operational"
  verifies    = [fr.missing_issuer_report.criterion.reports_missing_issuer]
  steps       = ["Validate every v0.6.0 model without core errors under v0.7.0 rules.", "Validate every model in `examples/` and compare the diagnostics with v0.6.0."]
  description = "No core errors. The examples give the same diagnostics as under v0.6.0."
  cites       = source.rfc_0006
}

# ---------------------------------------------------------------------------
# RFC 0007 section 6.9 (change scenarios)
# ---------------------------------------------------------------------------

scenario "add_scenario_case" {
  kind              = "change"
  verifies          = [fr.scenario_case.criterion.closed_case_list, fr.scenario_case.criterion.case_edit_isolated]
  vary              = [dp.case_list]
  expect_affected   = [fr.scenario_case]
  expect_unaffected = [fr.pattern_behavior, fr.team_policy]
  steps             = ["Add `case` to one scenario.", "Compare the IR and the diagnostics of the model."]
  description       = "The IR of that scenario changes. `EM008` or `EM304` can appear on that scenario only."
  under             = context.accepted_edits
  cites             = source.rfc_0007
}

scenario "mark_empty_history" {
  kind              = "change"
  verifies          = [fr.empty_view_history.criterion.empty_start_stated, fr.empty_view_history.criterion.missing_given_fails]
  vary              = [dp.empty_history_mark]
  expect_affected   = [fr.empty_view_history]
  expect_unaffected = [fr.scenario_case, fr.state_view_scenarios, fr.automation_view_scenarios]
  steps             = ["Run `emhcl validate` on a view scenario with no `given` step and no `empty_history`.", "Set `empty_history = true` on that scenario.", "Run `emhcl validate` again."]
  description       = "`EM301` disappears from that scenario. Nothing else changes."
  under             = context.accepted_edits
  cites             = source.rfc_0007
}

scenario "add_no_dispatch_step" {
  kind              = "change"
  verifies          = [fr.dispatch_assertions.criterion.dispatch_stated]
  vary              = [dp.dispatch_steps]
  expect_affected   = [fr.dispatch_assertions]
  expect_unaffected = [fr.scenario_case]
  steps             = ["Add `expect_no_dispatch = true` to a `then` command step.", "Run `emhcl validate`."]
  description       = "The meaning of that step changes. `EM305` can appear if another step states the opposite."
  under             = context.accepted_edits
  cites             = source.rfc_0007
}

scenario "set_aggregate_identity" {
  kind              = "change"
  verifies          = [fr.stream_identity.criterion.identity_field_required]
  vary              = [dp.aggregate_identity]
  expect_affected   = [fr.stream_identity]
  expect_unaffected = [fr.stream_lifecycle, fr.typed_integrity]
  steps             = ["Set `identity` on an aggregate.", "Run `emhcl validate`."]
  description       = "`EM018` on each event of that aggregate without an identity field. Nothing else changes."
  under             = context.accepted_edits
  cites             = source.rfc_0007
}

scenario "rename_lifecycle_state" {
  kind              = "failure"
  verifies          = [fr.stream_lifecycle.criterion.lifecycle_resolves]
  vary              = [dp.lifecycle_block]
  expect_affected   = [fr.stream_lifecycle, fr.element_evidence]
  expect_unaffected = [fr.pattern_behavior, fr.board_story, fr.chapter_grouping]
  steps             = ["Rename a lifecycle state without repair of its references.", "Run `emhcl validate`."]
  description       = "`EM102` at each reference to the state, in the lifecycle and in records. No workflow, scenario, board, or chapter changes."
  cites             = source.rfc_0007
}

scenario "rename_sourced_field" {
  kind            = "failure"
  verifies        = [fr.typed_integrity.criterion.exact_resolution]
  vary            = [dp.field_source_block]
  expect_affected = [fr.field_sources]
  steps           = ["Rename a field that a field source names, without repair.", "Run `emhcl validate`."]
  description     = "`EM102` at the field source and at each record on that field."
  cites           = source.rfc_0007
}

scenario "rename_list_subfield" {
  kind            = "failure"
  verifies        = [fr.typed_integrity.criterion.exact_resolution]
  vary            = [dp.field_source_block]
  expect_affected = [fr.field_sources]
  steps           = ["Rename a subfield under a list field, without repair.", "Run `emhcl validate`."]
  description     = "`EM102` at each old reference. Other paths with the same final name stay distinct."
  cites           = source.rfc_0007
}

scenario "change_conversion_description" {
  kind              = "change"
  verifies          = [fr.field_sources.criterion.no_formulas]
  vary              = [dp.field_source_block]
  expect_affected   = [fr.field_sources]
  expect_unaffected = [fr.typed_integrity, fr.pattern_behavior]
  steps             = ["Change only the `description` of a field source.", "Compare the IR."]
  description       = "The stated rule and its IR text change. No type comparison, edge, scenario rule, or formula execution changes."
  under             = context.accepted_edits
  cites             = source.rfc_0007
}

scenario "remove_edge_of_field_source" {
  kind            = "failure"
  verifies        = [fr.field_sources.criterion.sources_along_edges]
  vary            = [dp.pattern_grammar]
  expect_affected = [fr.field_sources]
  steps           = ["Remove a canonical edge that a field source uses.", "Run `emhcl validate`."]
  description     = "`EM202` at the field source."
  cites           = source.rfc_0007
}

scenario "change_hotspot_kind" {
  kind              = "change"
  verifies          = [fr.open_record_kinds.criterion.record_kind_stated, fr.open_record_kinds.criterion.status_controls_signal]
  vary              = [dp.hotspot_attributes]
  expect_affected   = [fr.open_record_kinds]
  expect_unaffected = [fr.team_policy, fr.signal_severity]
  steps             = ["Change the `kind` of a hotspot.", "Read `hotspot_kind` in the IR and the `EM406` result."]
  description       = "`hotspot_kind` changes in the IR. `EM406` and its severity do not change."
  under             = context.accepted_edits
  cites             = source.rfc_0007
}

scenario "accept_debt_for_signal" {
  kind              = "change"
  verifies          = [fr.decision_records.criterion.choice_with_reason, fr.decision_records.criterion.policy_unchanged]
  vary              = [dp.decision_record]
  expect_affected   = [fr.decision_records]
  expect_unaffected = [fr.team_policy, fr.signal_severity]
  steps             = ["Add a `decision` with `kind = \"accepted_debt\"` for an `EM403` signal.", "Read the IR and the diagnostics."]
  description       = "A new IR record. `EM403` stays, with the same severity."
  under             = context.accepted_edits
  cites             = source.rfc_0007
}

scenario "edit_linked_decision" {
  kind              = "change"
  verifies          = [fr.open_record_kinds.criterion.status_controls_signal]
  vary              = [dp.decision_record]
  expect_unaffected = [fr.team_policy]
  steps             = ["Edit the statement of a decision that a hotspot names.", "Read the hotspot status and the `EM406` result."]
  description       = "The displayed answer changes. The decision ID, the link, the hotspot status, and the `EM406` result stay unchanged."
  under             = context.accepted_edits
  cites             = [source.rfc_0007, source.rfc_0003]
}

scenario "rename_decision" {
  kind            = "failure"
  verifies        = [fr.typed_integrity.criterion.exact_resolution]
  vary            = [dp.decision_record]
  expect_affected = [fr.element_evidence, fr.open_record_kinds]
  steps           = ["Rename a decision without repair of its references.", "Run `emhcl validate`."]
  description     = "`EM102` at each unrepaired evidence or hotspot reference, and with RFC 0003 also at each resolution link."
  cites           = source.rfc_0007
}

scenario "move_records_to_new_file" {
  kind              = "change"
  verifies          = [fr.file_layout.criterion.layout_preserves_model]
  vary              = [dp.file_union]
  expect_unaffected = [fr.element_evidence, fr.decision_records, fr.open_record_kinds]
  steps             = ["Move all records into a new member file.", "Compare the IR and the set of diagnostics."]
  description       = "Identical IR and diagnostic set. Only source locations change."
  under             = context.accepted_edits
  cites             = source.rfc_0007
}

scenario "profile_change_with_new_codes" {
  kind              = "change"
  verifies          = [fr.team_policy.criterion.profile_edit_isolated]
  vary              = [dp.profile_policy]
  expect_unaffected = [fr.stream_identity, fr.stream_lifecycle, fr.field_sources, fr.key_flags]
  steps             = ["Load a model that uses every v0.8.0 construct under `workshop`, `valid`, and `strict`.", "Compare the diagnostics."]
  description       = "Only `EM4xx` severities change. No new code is a judgment code."
  under             = context.accepted_edits
  cites             = source.rfc_0007
}

# ---------------------------------------------------------------------------
# RFC 0007 section 5.2 (selected acceptance rows)
# Each row checks only part of the criteria of its requirement. Thus these
# scenarios list no `verifies` and do not count as coverage of a criterion.
# ---------------------------------------------------------------------------

scenario "state_change_then_command" {
  kind        = "failure"
  steps       = ["Add a `then` step with a command to a `state_change` scenario.", "Run `emhcl validate`."]
  description = "`EM303`, as in v0.7.0. A `state_change` `then` step names an event or an error. The row checks only the `then` target, not the step counts."
  cites       = [source.rfc_0007, source.spec]
}

scenario "dispatch_to_unnamed_command" {
  kind        = "operational"
  steps       = ["In an action form scenario whose `when` step targets a processor, add a `then` step with a local command that the `to` list of the processor does not name.", "Run `emhcl validate`."]
  description = "Valid. The validator does not require an edge for a dispatch assertion."
  cites       = [source.rfc_0007, source.spec]
}

scenario "no_dispatch_without_edge" {
  kind        = "operational"
  steps       = ["In an action form scenario whose `when` step targets a processor, add a `then` step with `expect_no_dispatch = true` and a local command that has no edge from the processor.", "Run `emhcl validate` and read the step in the IR."]
  description = "Valid. The IR keeps the negative assertion. No possible dispatch path is inferred."
  cites       = [source.rfc_0007, source.spec]
}

scenario "list_subfield_reference" {
  kind        = "operational"
  steps       = ["Write a field reference that names a subfield of a field with `cardinality = \"List\"`.", "Run `emhcl validate`."]
  description = "Valid. The reference names the field definition inside list items, not a selected row. The row does not check the `EM202` edge rule."
  cites       = [source.rfc_0007, source.spec]
}

scenario "deduplication_key_on_internal_event" {
  kind        = "operational"
  steps       = ["Set `deduplication_key = true` on a field of an event of a context without `external = true`.", "Run `emhcl validate`."]
  description = "Valid, with no diagnostic. The row does not check `correlation_key` or the IR values."
  cites       = [source.rfc_0007, source.spec]
}

# ---------------------------------------------------------------------------
# Specification, section Diagnostics and Profiles. These rows are proposed
# acceptance procedures for rules that no RFC tests.
# ---------------------------------------------------------------------------

scenario "wide_connections" {
  kind              = "operational"
  verifies          = [fr.connection_signals.criterion.reports_wide_connection]
  vary              = [dp.connection_rules]
  expect_affected   = [fr.connection_signals]
  expect_unaffected = [fr.canonical_edges, fr.command_issuer]
  steps             = ["Load a model with a screen that flows to two commands, a command that flows to two events, and a read model that consumes two events.", "Read the judgment signals and the core result.", "Reduce each element to one connection and load the model again."]
  description       = "The first load gives `EM401`, `EM402`, and `EM403`, and the model stays valid. The second load gives none of them."
  origin            = "proposed"
  cites             = source.spec
}

scenario "one_workflow_holds_all_scenarios" {
  kind              = "operational"
  verifies          = [fr.scenario_spread_signal.criterion.reports_one_sided_scenarios]
  vary              = [dp.scenario_spread_rule]
  expect_affected   = [fr.scenario_spread_signal]
  expect_unaffected = [fr.scenario_fit]
  steps             = ["Load a model with two workflows, and with two scenarios in one of them.", "Add a scenario to the other workflow and load the model again.", "Keep exactly one scenario and load the model again.", "Remove every scenario and load the model again.", "Load a model with one workflow and two scenarios."]
  description       = "Only the first load gives `EM405`."
  origin            = "proposed"
  cites             = [source.spec, source.rfc_0009]
}

scenario "state_semantic_attributes" {
  kind              = "change"
  verifies          = [fr.stated_facts.criterion.facts_kept_as_stated]
  vary              = [dp.semantic_attributes]
  expect_affected   = [fr.stated_facts]
  expect_unaffected = [fr.board_story, fr.typed_integrity]
  steps             = ["Set `service` and `creates_aggregate = true` on a command and compare the IR.", "Remove both attributes and read the IR.", "Remove `question` from a read model and run `emhcl validate`."]
  description       = "The IR holds the two stated values, and then no value for them. The read model without a `question` is `EM000`."
  under             = context.accepted_edits
  origin            = "proposed"
  cites             = source.spec
}

scenario "change_presentation_data" {
  kind              = "change"
  verifies          = [fr.presentation_data.criterion.presentation_edit_isolated]
  vary              = [dp.presentation_blocks]
  expect_affected   = [fr.presentation_data]
  expect_unaffected = [fr.stated_facts, fr.pattern_behavior, fr.board_story]
  steps             = ["Set `sketched`, `tags`, and `group_id` on a screen, and add a `table` to its workflow.", "Compare the edges, the scenarios, the semantic fields, and the judgment signals with the model before the edit."]
  description       = "Only presentation data changes in the IR."
  under             = context.accepted_edits
  origin            = "proposed"
  cites             = source.spec
}

scenario "unknown_syntax_and_place" {
  kind              = "failure"
  verifies          = [fr.problem_reports.criterion.violation_located, fr.problem_reports.criterion.unknown_syntax_fails]
  vary              = [dp.diagnostic_registry]
  expect_affected   = [fr.problem_reports]
  expect_unaffected = [fr.team_policy]
  steps             = ["In the second file of a folder model, make one mistake at a time: an unknown block, an unknown attribute, a missing required attribute, a Boolean `title`, and an unknown workflow `status`.", "Run `emhcl validate` under each profile after each mistake."]
  description       = "`EM000` for the first three mistakes, `EM007` for the title, and `EM008` for the status. Each is an error in every profile and names the second file with the line and the column."
  origin            = "proposed"
  cites             = source.spec
}

scenario "ir_holds_every_fact" {
  kind              = "operational"
  verifies          = [fr.tool_model.criterion.one_normalized_shape, fr.tool_model.criterion.facts_readable_from_ir]
  vary              = [dp.ir_shape]
  expect_affected   = [fr.tool_model]
  expect_unaffected = [fr.typed_integrity, fr.pattern_behavior]
  steps             = ["Load `examples/method-facts.em.hcl` and write the typed IR as JSON.", "Compare each block, attribute, and flow edge of the source with the IR.", "Compare the JSON keys with the section Typed IR and Formatting of the specification.", "Remove a `title` and load the model again.", "Read the `status` of a hotspot that omits it."]
  description       = "The IR holds each fact of the source under the specified key. Each edge runs from its source to its target, and an edge from a catalog event has the `external` value of its context. The removed title is absent. The omitted hotspot status is `open` in the IR."
  origin            = "proposed"
  cites             = source.spec
}

# ---------------------------------------------------------------------------
# Complete criteria of one requirement. Each scenario groups the acceptance
# rows of an RFC, or the rules of the specification, for all criteria of one
# leaf requirement.
# ---------------------------------------------------------------------------

scenario "titles_and_identity" {
  kind              = "change"
  verifies          = [fr.literal_titles.criterion.title_edit_isolated, fr.literal_titles.criterion.no_derived_title]
  vary              = [dp.optional_titles, dp.qualified_namespace]
  expect_affected   = [fr.literal_titles]
  expect_unaffected = [fr.board_story, fr.typed_integrity]
  steps             = ["Load a workflow with a `title`, and change only the title.", "Rename the label of the workflow and repair every reference to it.", "Remove the title, rename the label again, and repair the references."]
  description       = "The first edit changes only the display text. The title stays the same after the first rename, and it stays absent after the second rename."
  under             = context.accepted_edits
  cites             = source.rfc_0004
}

scenario "evidence_rows" {
  kind              = "operational"
  verifies          = [fr.element_evidence.criterion.evidence_recorded, fr.element_evidence.criterion.certainty_edit_isolated]
  vary              = [dp.evidence_records]
  expect_affected   = [fr.element_evidence]
  expect_unaffected = [fr.decision_records, fr.pattern_behavior]
  steps             = ["Load an `evidence` record with `on`, `source`, `location`, and `certainty = \"stated\"`.", "Change the certainty to `\"implied\"` and compare the IR and the diagnostics.", "Remove `source`.", "Set `certainty = \"assumed\"` without a `source`.", "Set `certainty = \"likely\"`.", "Attach the record to another `evidence` record."]
  description       = "The first two loads are valid, and only this record changes. The missing source is `EM000`. The assumed record is valid. The unknown certainty is `EM008`, and the attachment is `EM101`."
  cites             = [source.rfc_0007, source.spec]
}

scenario "field_source_rows" {
  kind              = "operational"
  verifies          = [fr.field_sources.criterion.sources_along_edges, fr.field_sources.criterion.no_formulas]
  vary              = [dp.field_source_block]
  expect_affected   = [fr.field_sources]
  expect_unaffected = [fr.pattern_behavior]
  steps             = ["Load a field source from a screen field to a command field along `screen.to`, with different types and a stated conversion.", "Name a nested subfield under a list field as the input.", "Use an input element without an edge to the target element.", "Give the command field two inputs.", "Write a numeric index in the input reference."]
  description       = "The first two loads are valid, and the IR holds the inputs, the target path, and the description. The missing edge and the second input are `EM202`. The index is `EM101`. No step executes a conversion."
  cites             = [source.rfc_0007, source.spec]
}

scenario "key_flag_rows" {
  kind              = "operational"
  verifies          = [fr.key_flags.criterion.flags_stated]
  vary              = [dp.key_flags]
  expect_affected   = [fr.key_flags]
  expect_unaffected = [fr.scenario_case, fr.stream_identity]
  steps             = ["Set `correlation_key = true` on a `field` and `deduplication_key = true` on a `subfield`, and read the IR.", "Set `correlation_key = \"yes\"`.", "Set `deduplication_key = true` on a `field_type`."]
  description       = "The first load is valid without a diagnostic, and the IR holds both flags. The string is `EM007`. The flag on a `field_type` is `EM000`."
  cites             = [source.rfc_0007, source.spec]
}

scenario "screen_names_actor" {
  kind              = "operational"
  verifies          = [fr.issuer_actor.criterion.names_actor]
  vary              = [dp.screen_actor]
  expect_affected   = [fr.issuer_actor]
  expect_unaffected = [fr.command_issuer]
  steps             = ["Load a `state_change` whose screen has `actor` and flows to a command, and read the screen in the IR.", "Load the same model with `kind = \"api\"` on the screen.", "Name an actor that the model does not declare."]
  description       = "The IR holds the actor of the issuing screen for both kinds. The unknown actor is `EM102`."
  origin            = "proposed"
  cites             = [source.rfc_0006, source.spec]
}

scenario "interface_addresses" {
  kind              = "operational"
  verifies          = [fr.interface_address.criterion.address_recorded]
  vary              = [dp.interface_address]
  expect_affected   = [fr.interface_address]
  expect_unaffected = [fr.missing_issuer_report]
  steps             = ["Set `api_endpoint` on an API screen and `prototype` on a UI screen, and add a `screen_image` with a `url` to the workflow.", "Read the IR."]
  description       = "Valid. The IR holds the route, the prototype, and the `url` of the image."
  origin            = "proposed"
  cites             = [source.rfc_0006, source.spec]
}

scenario "state_change_rows" {
  kind              = "operational"
  verifies          = [fr.state_change_scenarios.criterion.state_change_shape]
  vary              = [dp.state_change_production]
  expect_affected   = [fr.state_change_scenarios]
  expect_unaffected = [fr.canonical_edges]
  steps             = ["Load a `state_change` scenario with one command `when` step, one event `then` step, and no `given` step.", "Add an event `given` step and an error `then` step.", "Remove the `when` step, and in another load use two `when` steps.", "Remove every `then` step.", "Name a read model in a `given` step, and in another load in a `then` step."]
  description       = "The first two loads are valid. Each wrong count is `EM301`. Each read model target is `EM303`."
  origin            = "proposed"
  cites             = source.spec
}

scenario "dispatch_rows" {
  kind              = "operational"
  verifies          = [fr.dispatch_assertions.criterion.dispatch_stated, fr.dispatch_assertions.criterion.no_edge_required]
  vary              = [dp.dispatch_steps]
  expect_affected   = [fr.dispatch_assertions]
  expect_unaffected = [fr.canonical_edges]
  steps             = ["In an action form scenario whose `when` step targets a processor, add a `then` step with a local command that the processor does not flow to.", "Set `expect_no_dispatch = true` on that step.", "Add a second `then` step that names the same command without the attribute.", "Change the `when` step to a command."]
  description       = "The first two loads are valid, and no edge is necessary. The contradiction is `EM305`. A `then` command step after a command `when` step is `EM303`."
  cites             = [source.rfc_0007, source.spec]
}

# ---------------------------------------------------------------------------
# RFC 0011 section 5
# ---------------------------------------------------------------------------

scenario "error_kind_rows" {
  kind              = "operational"
  verifies          = [fr.refusal_name.criterion.name_apart_from_text, fr.refusal_name.criterion.name_checked]
  vary              = [dp.error_kind]
  expect_affected   = [fr.refusal_name]
  expect_unaffected = [fr.pattern_behavior, fr.scenario_case, fr.typed_integrity, fr.team_policy]
  steps             = ["Load a `state_change` scenario whose `then` step has `error` and `error_kind = \"insufficient_funds\"`, and read the step in the IR.", "Change only the text of `error` and read the step again.", "Remove `error_kind` and read the step again.", "Set `error_kind = \"Insufficient Funds\"`, and in another load `error_kind = \"\"`.", "Set `error_kind = true`.", "Set `error_kind` on a `given` event step, on a `then` event step, and on a `then` command step of an action form scenario whose `when` step targets a processor.", "Set `error_kind` on the `error` step of a view scenario."]
  description       = "The first two loads are valid, and the name stays the same. The third load is valid, and the name is absent. The bad spelling and the empty string are `EM003`. The Boolean value is `EM007`. Each step with another legal target is `EM304`. The view scenario is valid."
  cites             = [source.rfc_0011, source.spec]
}

scenario "error_kind_on_misplaced_target" {
  kind        = "failure"
  steps       = ["Put `error` and `error_kind` on a `given` step.", "Put `error_kind` on a `then` step without a target.", "Put `error_kind` on a `then` command step of a `state_change` scenario."]
  description = "`EM303`, `EM302`, and `EM303`, without an additional `EM304`. The row checks only the codes of the step."
  cites       = [source.rfc_0011, source.spec]
}

scenario "equal_error_kinds" {
  kind              = "change"
  vary              = [dp.error_kind]
  expect_unaffected = [fr.typed_integrity, fr.scenario_case, fr.team_policy]
  steps             = ["Give two error steps of one workflow the same `error_kind` and different texts.", "Give one of them another `error_kind`.", "Run `emhcl validate` after each step."]
  description       = "Valid in both loads, without a diagnostic. The validator does not compare the values."
  under             = context.accepted_edits
  cites             = [source.rfc_0011, source.spec]
}

# ---------------------------------------------------------------------------
# RFC 0010 section 5
# ---------------------------------------------------------------------------

scenario "add_part" {
  kind              = "change"
  verifies          = [fr.part_grouping.criterion.part_edit_isolated, fr.part_grouping.criterion.one_part_for_each_chapter]
  vary              = [dp.part_membership]
  expect_affected   = [fr.part_grouping]
  expect_unaffected = [fr.board_story, fr.chapter_grouping, fr.pattern_behavior, fr.team_policy]
  steps             = ["Add a part that lists one of two chapters.", "Compare the board sequence, the chapters, the edges, and the diagnostics.", "Remove the part again."]
  description       = "Only the list of parts changes. The chapter outside the part gets no diagnostic."
  under             = context.accepted_edits
  cites             = source.rfc_0010
}

scenario "reverse_part_list" {
  kind              = "change"
  verifies          = [fr.part_grouping.criterion.part_list_is_set]
  vary              = [dp.part_membership]
  expect_unaffected = [fr.part_grouping, fr.board_story, fr.chapter_grouping, fr.ordered_ir]
  steps             = ["Reverse the `chapters` list of a part.", "Compare the IR with the IR before the edit."]
  description       = "The IR is identical."
  under             = context.accepted_edits
  cites             = source.rfc_0010
}

scenario "reverse_board_with_parts" {
  kind              = "change"
  verifies          = [fr.board_story.criterion.board_edit_isolated, fr.part_grouping.criterion.part_edit_isolated]
  vary              = [dp.board_list]
  expect_affected   = [fr.board_story]
  expect_unaffected = [fr.part_grouping, fr.chapter_grouping]
  steps             = ["Reverse `board.workflows` in a model with parts.", "Compare the parts and the chapters in the IR."]
  description       = "The story sequence reverses. Every part and every chapter keeps its members."
  under             = context.accepted_edits
  cites             = source.rfc_0010
}

scenario "part_in_separate_file" {
  kind              = "change"
  verifies          = [fr.file_layout.criterion.layout_preserves_model]
  vary              = [dp.file_union]
  expect_unaffected = [fr.part_grouping, fr.chapter_grouping, fr.ordered_ir]
  steps             = ["Move a part into its own member file.", "Compare the IR and the set of diagnostic codes and severities."]
  description       = "Both match."
  under             = context.accepted_edits
  cites             = source.rfc_0010
}

scenario "invalid_parts" {
  kind        = "failure"
  verifies    = [fr.part_grouping.criterion.one_part_for_each_chapter, fr.typed_integrity.criterion.exact_resolution, fr.problem_reports.criterion.unknown_syntax_fails]
  vary        = [dp.part_membership]
  steps       = ["List one chapter in two parts.", "List one chapter twice in one part.", "Write a part with an empty `chapters` list, and in another load without `chapters`.", "Name a workflow in `chapters`, and in another load a chapter that does not exist.", "Name a part in the `on` attribute of a hotspot, and in another load in the `chapters` list of another part."]
  description = "`EM019`, `EM002`, `EM005`, `EM000`, `EM101`, `EM102`, and `EM101` for each use of a part as a target."
  cites       = source.rfc_0010
}
