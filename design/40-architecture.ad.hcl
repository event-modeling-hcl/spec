# Logical module responsibilities and runtime composition.
# Source: RFC 0004 sections 4.4 and 4.5, RFC 0007 section 4.1, and RFC 0011
# section 4.
#
# These are logical responsibilities, not separate services. All state is per
# load, except the formatter output. A tool must not combine declarations
# from different load attempts. RFC 0005 and RFC 0006 name no module for their
# new controls. They state only that "the validator owns acceptance". RFC 0007
# section 4.1 puts its new rules into the validator steps but names no module.
# The assignment of the controls of these three RFCs to modules is thus an
# inference. It follows the steps: the scenario rules (`EM304`, `EM305`) and the
# flow rule (`EM202`) belong to the pattern rules, and the structure rules
# (`EM017`, `EM018`) belong to the stream rules.
#
# A state has one owning control. Several controls find pattern violations, so
# the pattern diagnostics are outputs here, not owned state.

# ---------------------------------------------------------------------------
# Owned state
# ---------------------------------------------------------------------------

state "source_snapshot" {
  description = "Source locations and the declaration union of one load."
  cites       = source.rfc_0004
}

state "bindings" {
  description = "ID spaces, resolved references, type bindings, and the results of literal checks."
  cites       = source.rfc_0004
}

state "story_sequence" {
  description = "The story sequence of the board."
  cites       = source.rfc_0004
}

state "group_membership" {
  description = "The workflow membership of each chapter."
  cites       = source.rfc_0004
}

state "part_membership" {
  description = "The chapter membership of each part."
  cites       = source.rfc_0010
}

state "title_text" {
  description = "The presence and the text of each literal title."
  cites       = source.rfc_0004
}

state "contract_origins" {
  description = "The origin of each contract, from the `external` flag of its context."
  cites       = source.rfc_0004
}

state "workshop_records" {
  description = "Actors, teams, systems, owners, hotspots, workflow status, and the `EM406` signal."
  cites       = source.rfc_0004
}

state "connection_signals" {
  description = "The signals `EM401`, `EM402`, and `EM403` of one load, without severity."
  cites       = source.rfc_0004
}

state "issuer_signals" {
  description = "The `EM404` signals of one load, without severity."
  cites       = source.rfc_0004
}

state "scenario_spread_signal" {
  description = "The `EM405` signal of one load, without severity."
  cites       = source.rfc_0004
}

state "field_sources" {
  description = "The stated sources of the fields of each workflow."
  cites       = source.rfc_0007
}

state "stream_identities" {
  description = "The identity type of each aggregate that names one."
  cites       = source.rfc_0007
}

state "lifecycles" {
  description = "The lifecycles with their states, transitions, and invalid transitions."
  cites       = source.rfc_0007
}

state "evidence" {
  description = "The evidence sources and the evidence records."
  cites       = source.rfc_0007
}

state "decisions" {
  description = "The decision records."
  cites       = source.rfc_0007
}

state "hotspot_kinds" {
  description = "The kind, the category, the options, and the concerns of each hotspot."
  cites       = source.rfc_0007
}

state "normalized_ir" {
  description = "The immutable normalized result of one load, with the off-board set and the boundary marks."
  cites       = source.rfc_0004
}

state "policy_status" {
  description = "The severity of each judgment signal and the policy acceptance of the load."
  cites       = source.rfc_0004
}

state "replacement_text" {
  description = "The formatted replacement text of one source file."
  cites       = source.rfc_0004
}

# ---------------------------------------------------------------------------
# Realization modules
# ---------------------------------------------------------------------------

module "source_assembly" {
  realizes         = [dp.file_union]
  inputs           = ["The model path: one `.em.hcl` file or a folder.", "The bytes of each member file."]
  outputs          = ["One model snapshot: the union of the top-level blocks with their source locations."]
  owns_state       = [state.source_snapshot]
  invariants       = ["File layout does not set semantic order.", "Each member file parses on its own."]
  dependencies     = []
  failure_behavior = "A read failure or a parse failure returns diagnostics and no core model."
  acceptance_checks = [fr.file_layout.criterion.layout_preserves_model]
  origin           = "source"
  cites            = [source.rfc_0004, source.spec]
}

module "schema_check" {
  realizes          = [dp.diagnostic_registry]
  inputs            = ["The blocks, attributes, and values of the model snapshot."]
  outputs           = ["Core diagnostics for unknown syntax.", "The codes and the report form that every other module uses."]
  owns_state        = []
  dependencies      = [module.source_assembly]
  invariants        = ["Each code has one meaning.", "Each core code is an error in every profile."]
  failure_behavior  = "An unknown block, attribute, or value, or a missing required attribute, stops the core model."
  acceptance_checks = [fr.problem_reports.criterion.violation_located, fr.problem_reports.criterion.unknown_syntax_fails]
  origin            = "inferred"
  cites             = [source.spec, source.analysis_v040]
}

# One module realizes each control, so the pattern rules module keeps
# `dp.field_source_block`. This module makes the exact lookup of each field
# reference (RFC 0007 section 4.1), also for a record without a `field_source`.
module "binding" {
  realizes          = [dp.qualified_namespace]
  inputs            = ["The declaration union of the model snapshot."]
  outputs           = ["Resolved references, also field references, with type bindings and literal check results."]
  owns_state        = [state.bindings]
  dependencies      = [module.source_assembly]
  invariants        = ["Each accepted reference has one target of the expected kind.", "Each literal conforms to its bound type."]
  failure_behavior  = "Missing, duplicate, or wrong targets, missing types, and bad literals stop the core model."
  acceptance_checks = [fr.typed_integrity.criterion.exact_resolution, fr.typed_integrity.criterion.explicit_types, fr.typed_integrity.criterion.conforming_examples, fr.typed_integrity.criterion.stable_bindings, fr.typed_integrity.criterion.fields_list_binds_types]
  origin            = "source"
  cites             = source.rfc_0004
}

module "pattern_rules" {
  realizes          = [dp.element_sets, dp.edge_tables, dp.state_change_production, dp.state_view_production, dp.action_form, dp.view_form, dp.issuer_edges, dp.screen_actor, dp.screen_kind, dp.interface_address, dp.issuer_signal_rule, dp.connection_rules, dp.scenario_spread_rule, dp.case_list, dp.error_kind, dp.empty_history_mark, dp.dispatch_steps, dp.field_source_block]
  inputs            = ["Bound workflows."]
  outputs           = ["Pattern diagnostics.", "The judgment signals `EM401` to `EM405`, without severity.", "Scenario facts and field sources."]
  owns_state        = [state.connection_signals, state.issuer_signals, state.scenario_spread_signal, state.field_sources]
  dependencies      = [module.binding]
  invariants        = ["Each workflow fits the grammar of its keyword.", "Signals have no severity."]
  failure_behavior  = "Any objective violation stops the core model."
  acceptance_checks = [
    fr.pattern_behavior.criterion.valid_pattern_instance,
    fr.pattern_behavior.criterion.invalid_behavior_fails,
    fr.allowed_elements.criterion.element_allowed,
    fr.canonical_edges.criterion.canonical_spelling,
    fr.state_change_scenarios.criterion.state_change_shape,
    fr.state_view_scenarios.criterion.state_view_shape,
    fr.automation_action_scenarios.criterion.action_targets_legal,
    fr.automation_view_scenarios.criterion.list_content_targets_legal,
    fr.command_issuer.criterion.one_issuer,
    fr.issuer_actor.criterion.names_actor,
    fr.interface_form.criterion.form_in_ir,
    fr.interface_address.criterion.address_recorded,
    fr.missing_issuer_report.criterion.reports_missing_issuer,
    fr.connection_signals.criterion.reports_wide_connection,
    fr.scenario_spread_signal.criterion.reports_one_sided_scenarios,
    fr.scenario_case.criterion.closed_case_list,
    fr.scenario_case.criterion.case_edit_isolated,
    fr.refusal_name.criterion.name_apart_from_text,
    fr.refusal_name.criterion.name_checked,
    fr.empty_view_history.criterion.empty_start_stated,
    fr.empty_view_history.criterion.missing_given_fails,
    fr.dispatch_assertions.criterion.dispatch_stated,
    fr.dispatch_assertions.criterion.no_edge_required,
    fr.field_sources.criterion.sources_along_edges,
    fr.field_sources.criterion.no_formulas,
  ]
  cites             = [source.rfc_0004, source.rfc_0005, source.rfc_0006, source.rfc_0007, source.rfc_0011]
}

module "board_projection" {
  realizes          = [dp.board_list]
  inputs            = ["The bound board list."]
  outputs           = ["The story sequence."]
  owns_state        = [state.story_sequence]
  dependencies      = [module.binding]
  invariants        = ["The sequence equals the list.", "No workflow repeats."]
  failure_behavior  = "A missing or repeated board, or a repeated or unknown entry, stops the core model."
  acceptance_checks = [fr.board_story.criterion.sequence_equals_list, fr.board_story.criterion.board_edit_isolated]
  origin            = "source"
  cites             = source.rfc_0004
}

module "chapter_projection" {
  realizes          = [dp.chapter_membership]
  inputs            = ["Accepted chapter membership sets.", "Workflow IDs."]
  outputs           = ["Group membership."]
  owns_state        = [state.group_membership]
  dependencies      = [module.binding]
  invariants        = ["At most one chapter for each workflow.", "Membership does not set board order."]
  failure_behavior  = "Bad membership stops the core model. No coverage warning exists."
  acceptance_checks = [fr.chapter_grouping.criterion.membership_edit_isolated]
  origin            = "source"
  cites             = source.rfc_0004
}

module "part_projection" {
  realizes          = [dp.part_membership]
  inputs            = ["Accepted part membership sets.", "Chapter IDs."]
  outputs           = ["Part membership."]
  owns_state        = [state.part_membership]
  dependencies      = [module.binding]
  invariants        = ["At most one part for each chapter.", "A part sets no order and changes no chapter."]
  failure_behavior  = "Bad membership stops the core model. No coverage warning exists."
  acceptance_checks = [fr.part_grouping.criterion.part_edit_isolated, fr.part_grouping.criterion.part_list_is_set, fr.part_grouping.criterion.one_part_for_each_chapter]
  origin            = "source"
  cites             = source.rfc_0010
}

module "title_projection" {
  realizes          = [dp.optional_titles]
  inputs            = ["Optional literal titles."]
  outputs           = ["Title presence and text."]
  owns_state        = [state.title_text]
  dependencies      = [module.binding]
  invariants        = ["No derived titles.", "Identity stays separate from the title."]
  failure_behavior  = "Invalid title syntax is a core error."
  acceptance_checks = [fr.literal_titles.criterion.title_edit_isolated, fr.literal_titles.criterion.no_derived_title]
  origin            = "source"
  cites             = source.rfc_0004
}

module "origin_record" {
  realizes          = [dp.external_flag]
  inputs            = ["The `external` flags of the contexts."]
  outputs           = ["The origin of each contract."]
  owns_state        = [state.contract_origins]
  dependencies      = [module.binding]
  invariants        = ["One origin statement for each contract.", "No workflow rule reads it."]
  failure_behavior  = "An invalid flag value is a core error."
  acceptance_checks = [fr.contract_origin.criterion.single_origin_statement]
  origin            = "source"
  cites             = source.rfc_0004
}

module "workshop_records" {
  realizes          = [dp.workshop_record_blocks, dp.hotspot_attributes]
  inputs            = ["Actors, teams, systems, owners, hotspots, and workflow status."]
  outputs           = ["Workshop records.", "The `EM406` signal, without severity."]
  owns_state        = [state.workshop_records, state.hotspot_kinds]
  dependencies      = [module.binding]
  invariants        = ["No record adds an edge, a scenario, an order, or a membership."]
  failure_behavior  = "A bad attachment is a reference error of the binding module."
  acceptance_checks = [fr.workshop_records.criterion.no_behavior_effect, fr.open_record_kinds.criterion.record_kind_stated, fr.open_record_kinds.criterion.status_controls_signal]
  origin            = "source"
  cites             = [source.rfc_0004, source.rfc_0007]
}

module "stream_rules" {
  realizes          = [dp.aggregate_identity, dp.lifecycle_block]
  inputs            = ["Bound aggregates, events, and lifecycles."]
  outputs           = ["Stream identities and lifecycles.", "`EM017` and `EM018` diagnostics."]
  owns_state        = [state.stream_identities, state.lifecycles]
  dependencies      = [module.binding]
  invariants        = ["Each aggregate has at most one lifecycle.", "Each event of an aggregate with an identity has a field of the identity type.", "No transition enters the edge list."]
  failure_behavior  = "An `EM017` or `EM018` violation stops the core model."
  acceptance_checks = [fr.stream_identity.criterion.identity_field_required, fr.stream_lifecycle.criterion.lifecycle_resolves]
  origin            = "inferred"
  cites             = [source.rfc_0007, source.spec]
}

module "method_records" {
  realizes          = [dp.evidence_records, dp.decision_record]
  inputs            = ["Bound evidence sources, evidence, and decisions."]
  outputs           = ["Evidence records and decision records."]
  owns_state        = [state.evidence, state.decisions]
  dependencies      = [module.binding]
  invariants        = ["A record changes no diagnostic, no severity, and no other model fact."]
  failure_behavior  = "A record without a required attribute stops the core model. A bad attachment is a reference error of the binding module."
  acceptance_checks = [fr.element_evidence.criterion.evidence_recorded, fr.element_evidence.criterion.certainty_edit_isolated, fr.decision_records.criterion.choice_with_reason, fr.decision_records.criterion.policy_unchanged]
  origin            = "inferred"
  cites             = [source.rfc_0007, source.spec]
}

module "attribute_projection" {
  realizes          = [dp.semantic_attributes, dp.presentation_blocks, dp.key_flags]
  inputs            = ["The attributes and the `table` blocks of the bound elements."]
  outputs           = ["Semantic fields and presentation fields for each element."]
  owns_state        = []
  dependencies      = [module.binding]
  invariants        = ["Each value stays as stated.", "Presentation data stays apart from the semantic fields."]
  failure_behavior  = "A missing required attribute or a value of the wrong kind stops the core model."
  acceptance_checks = [fr.stated_facts.criterion.facts_kept_as_stated, fr.presentation_data.criterion.presentation_edit_isolated, fr.key_flags.criterion.flags_stated]
  origin            = "inferred"
  cites             = [source.spec, source.rfc_0007]
}

module "ir_assembly" {
  realizes          = [dp.ir_sort_keys, dp.ir_shape]
  inputs            = ["The accepted projections of one load."]
  outputs           = ["The immutable normalized IR, with the off-board set and the boundary marks."]
  owns_state        = [state.normalized_ir]
  dependencies      = [module.binding, module.pattern_rules, module.board_projection, module.chapter_projection, module.part_projection, module.title_projection, module.origin_record, module.workshop_records, module.stream_rules, module.method_records, module.attribute_projection]
  invariants        = ["Deterministic collections.", "Explicit story order.", "Canonical edges."]
  failure_behavior  = "No IR on a core failure. The module never substitutes an old result."
  acceptance_checks = [fr.ordered_ir.criterion.identical_order, fr.determinism.criterion.layout_independent_ir, fr.tool_model.criterion.one_normalized_shape, fr.tool_model.criterion.facts_readable_from_ir]
  origin            = "source"
  cites             = source.rfc_0004
}

module "policy_evaluator" {
  realizes          = [dp.severity_map, dp.read_only_policy]
  inputs            = ["Read-only judgment signals.", "The selected profile."]
  outputs           = ["The severity of each signal.", "Policy status."]
  owns_state        = [state.policy_status]
  dependencies      = [module.pattern_rules, module.workshop_records]
  invariants        = ["Cannot change, gate, or suppress the IR."]
  failure_behavior  = "Policy rejection changes status and diagnostics only."
  acceptance_checks = [fr.signal_severity.criterion.profile_severity, fr.policy_isolation.criterion.core_unchanged]
  origin            = "source"
  cites             = source.rfc_0004
}

module "formatter" {
  realizes          = [dp.formatter_rules]
  inputs            = ["One syntactically valid source file."]
  outputs           = ["Replacement text for that file."]
  owns_state        = [state.replacement_text]
  invariants        = ["Stable formatting without a model rewrite.", "Two passes give identical bytes."]
  dependencies      = []
  failure_behavior  = "A syntax failure reports diagnostics and does not overwrite the source."
  acceptance_checks = [fr.stable_formatting.criterion.two_passes_match, fr.stable_formatting.criterion.no_ir_change]
  origin            = "source"
  cites             = source.rfc_0004
}

# ---------------------------------------------------------------------------
# Runtime composition (RFC 0004 section 4.5, RFC 0007 section 4.1).
# A nested list is a summation junction: independent outcomes without order.
# Sequence is a control junction. No feedback junction exists. Fixing an
# invalid model is author work, not an automatic retry loop.
# ---------------------------------------------------------------------------

flow "core_load" {
  owner  = module.ir_assembly
  input  = "A model path."
  output = "One complete typed IR, or diagnostics and no core model. Never a partial semantic model."
  steps = [
    module.source_assembly,
    module.schema_check,
    module.binding,
    [module.pattern_rules, module.board_projection, module.chapter_projection, module.part_projection, module.title_projection, module.origin_record, module.workshop_records, module.stream_rules, module.method_records, module.attribute_projection],
    module.ir_assembly,
  ]
  origin = "source"
  cites  = [source.rfc_0004, source.rfc_0007]
}

flow "policy_evaluation" {
  owner  = module.policy_evaluator
  input  = "The judgment signals of one load and the selected profile."
  output = "The severity of each signal and the policy status. The mapping cannot gate IR construction, and it need not wait for the IR."
  steps = [
    [module.pattern_rules, module.workshop_records],
    module.policy_evaluator,
  ]
  origin = "source"
  cites  = source.rfc_0004
}

flow "format_file" {
  owner  = module.formatter
  input  = "One source file."
  output = "Formatted text for that file. Formatting is separate from validation."
  steps  = [module.formatter]
  origin = "source"
  cites  = [source.rfc_0004, source.analysis_v040]
}
