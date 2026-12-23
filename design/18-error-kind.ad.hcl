# The error kind branch of level 1: a stable name for a refusal (RFC 0011).
#
# A refusal is an outcome in which the system does not do what a step asked.
# An `error` step states it. This file holds the need, the requirement, the
# control, every cell of the new pair against the other pairs of level 1, and
# the decision with its rejected alternatives.
#
# The pair is a sibling of `fr.scenario_case`, not a child of the scenario
# table. Like a case, the name changes no target and no count of a step.

# ---------------------------------------------------------------------------
# Need, requirement, and control
# ---------------------------------------------------------------------------

need "stable_refusal_name" {
  statement   = "Software that handles a refusal refers to it by a name that stays the same when its reason text is improved or translated."
  why         = "API clients react to the name, tests assert it, and generated code returns it. Without a place for it, authors put a prefix into the text that a domain expert reads."
  stakeholder = stakeholder.tool_authors
  origin      = "source"
  cites       = [source.issue_1, source.rfc_0011]
}

fr "refusal_name" {
  alias      = "RFC 0011 FR1"
  parent     = dp.explicit_controls
  need       = need.stable_refusal_name
  statement  = "An error step can state which refusal it is, apart from the reason that a person reads."
  bounded_by = [constraint.additive_v090, constraint.v070_controls_stay, constraint.source_only_authority]
  origin     = "source"
  cites      = [source.issue_1, source.rfc_0011]

  criterion "name_apart_from_text" {
    statement = "An edit of the reason text leaves the name unchanged, and an edit of the name leaves the reason text unchanged. No rule derives one from the other. An error step without a name is valid, and its name is absent."
    origin    = "source"
    cites     = [source.issue_1, source.rfc_0011]
  }

  criterion "name_checked" {
    statement = "A name that is not lower snake case fails with `EM003`. A name on a step whose legal target is not `error` fails with `EM304`."
    origin    = "source"
    cites     = [source.issue_1, source.rfc_0011]
  }
}

dp "error_kind" {
  alias          = "RFC 0011 DP1"
  controls       = [fr.refusal_name]
  responsibility = <<-EOT
    The optional step attribute `error_kind`. Its value is a string with the
    spelling of a label. Another string is `EM003`, also the empty string. The
    list of the values is open: each model selects its own names. The attribute
    is legal on a step whose target is `error`, in each scenario form that
    allows this target. On a step with another legal target, it is `EM304`. It
    adds no `EM304` to a step that already has `EM302` or `EM303`. Equal values
    in the scenarios of one workflow name the same refusal. No rule compares a
    value with the reason text, the case, another step, or a lifecycle.
  EOT
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0011, source.spec]
}

# ---------------------------------------------------------------------------
# Row of the new requirement
# ---------------------------------------------------------------------------

influence {
  from             = [dp.error_kind]
  to               = fr.refusal_name
  effect           = "material"
  mechanism        = "The attribute holds the name in its own place, so the text and the name change apart from each other. Its rules check the spelling and the step."
  mechanism_source = "source"
  cites            = source.rfc_0011
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.refusal_name
  effect           = "material"
  mechanism        = "The value uses the spelling rule of a label, which the namespace owns. A change of that rule changes the legal names."
  mechanism_source = "source"
  cites            = source.rfc_0011
}

influence {
  from             = [dp.pattern_grammar]
  to               = fr.refusal_name
  effect           = "material"
  mechanism        = "The scenario table decides which steps can have the target `error`, and only these steps can have a name."
  mechanism_source = "source"
  cites            = source.rfc_0011
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag, dp.workshop_record_blocks]
  to      = fr.refusal_name
  effect  = "none"
  because = "Each of these controls owns another concern and writes no scenario step. A layout edit moves whole blocks and keeps their content."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0004]
}

influence {
  from    = [dp.case_list, dp.empty_history_mark, dp.dispatch_steps]
  to      = fr.refusal_name
  effect  = "none"
  because = "A case states the kind of business rule of a scenario, not the refusal, and no rule compares the two. The history mark sets the count of `given` steps, and a dispatch assertion has a command as its target."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.lifecycle_block]
  to      = fr.refusal_name
  effect  = "none"
  because = "An invalid transition has its own ID and no `error_kind`. No rule reads a lifecycle to find or to check the name of a refusal."
  under   = context.accepted_edits
  cites   = source.rfc_0011
}

influence {
  from    = [dp.aggregate_identity, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags, dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.refusal_name
  effect  = "none"
  because = "No stream fact, record, field fact, or element attribute names a refusal or changes the target of a step. A step tag is presentation data and states no name."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.canonical_order]
  to      = fr.refusal_name
  effect  = "none"
  because = "Formatting never changes meaning. The formatter never adds, removes, or rewrites a name."
  under   = context.accepted_edits
  cites   = source.rfc_0011
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.refusal_name
  effect  = "none"
  because = "Diagnostics and the IR are outputs. The error kind control owns the conditions of its codes, and the tool model alone requires the name in the IR."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.spec]
}

# ---------------------------------------------------------------------------
# Column of the new control
# ---------------------------------------------------------------------------

influence {
  from             = [dp.error_kind]
  to               = fr.determinism
  effect           = "material"
  mechanism        = "The attribute needs a place in the formatter order: directly after `error`."
  mechanism_source = "source"
  cites            = source.rfc_0011
}

influence {
  from             = [dp.error_kind]
  to               = fr.problem_reports
  effect           = "material"
  mechanism        = "The closed schema gets a new step attribute. `EM003` and `EM304` get a new condition."
  mechanism_source = "source"
  cites            = source.rfc_0011
}

influence {
  from             = [dp.error_kind]
  to               = fr.tool_model
  effect           = "material"
  mechanism        = "The name is a new fact, so the IR of a scenario step needs a field for it."
  mechanism_source = "source"
  cites            = source.rfc_0011
}

influence {
  from    = [dp.error_kind]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "The attribute adds no step target, changes no step count, and adds no element or edge. A step keeps exactly one target, `error`, with or without a name."
  under   = context.accepted_edits
  cites   = source.rfc_0011
}

influence {
  from    = [dp.error_kind]
  to      = fr.scenario_case
  effect  = "none"
  because = "The form of the scenario selects the group of cases. No case rule reads a step or its name."
  under   = context.accepted_edits
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.error_kind]
  to      = fr.empty_view_history
  effect  = "none"
  because = "The start rule reads the count of `given` steps, and a name adds no step."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.error_kind]
  to      = fr.dispatch_assertions
  effect  = "none"
  because = "A dispatch assertion has a command as its target, and `error_kind` is not legal on that step."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.error_kind]
  to      = fr.stream_lifecycle
  effect  = "none"
  because = "No lifecycle rule reads a scenario step. An invalid transition keeps its own ID and its own reason."
  under   = context.accepted_edits
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.error_kind]
  to      = fr.typed_integrity
  effect  = "none"
  because = "The value is a literal string. It declares no identity in the namespace, no reference names it, and no resolution changes."
  under   = context.accepted_edits
  cites   = source.rfc_0011
}

influence {
  from    = [dp.error_kind]
  to      = fr.team_policy
  effect  = "none"
  because = "RFC 0011 adds no judgment signal, and no signal reads the attribute. An error step without a name gets no diagnostic."
  under   = context.accepted_edits
  cites   = source.rfc_0011
}

influence {
  from    = [dp.error_kind]
  to      = fr.board_story
  effect  = "none"
  because = "The board alone sets the story sequence. A step attribute does not enter it."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0004]
}

influence {
  from    = [dp.error_kind]
  to      = fr.chapter_grouping
  effect  = "none"
  because = "Chapters alone write membership."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0004]
}

influence {
  from    = [dp.error_kind]
  to      = fr.file_layout
  effect  = "none"
  because = "The attribute refers to no file and to no block position."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0004]
}

influence {
  from    = [dp.error_kind]
  to      = fr.literal_titles
  effect  = "none"
  because = "A title is literal text. No rule makes a title from the name of a refusal."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0004]
}

influence {
  from    = [dp.error_kind]
  to      = fr.contract_origin
  effect  = "none"
  because = "The `external` flag of the context alone states the origin of a contract."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0004]
}

influence {
  from    = [dp.error_kind]
  to      = fr.workshop_records
  effect  = "none"
  because = "The attribute adds no record."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0004]
}

influence {
  from    = [dp.error_kind]
  to      = fr.stream_identity
  effect  = "none"
  because = "`EM018` reads the fields of events, not the attributes of a step."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.error_kind]
  to      = fr.element_evidence
  effect  = "none"
  because = "A scenario step is not an attach target."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.error_kind]
  to      = fr.decision_records
  effect  = "none"
  because = "A scenario step is not an attach target."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.error_kind]
  to      = fr.open_record_kinds
  effect  = "none"
  because = "A scenario step is not an attach target, and no hotspot rule reads one."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.error_kind]
  to      = fr.field_sources
  effect  = "none"
  because = "`EM202` reads field references and canonical edges only."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.error_kind]
  to      = fr.key_flags
  effect  = "none"
  because = "The flags are attributes of a field. A name of a refusal writes no field."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.rfc_0007]
}

influence {
  from    = [dp.error_kind]
  to      = fr.stated_facts
  effect  = "none"
  because = "The closed list covers the attributes of catalog and workflow elements. A scenario step is not an element."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.spec]
}

influence {
  from    = [dp.error_kind]
  to      = fr.presentation_data
  effect  = "none"
  because = "The name is a semantic fact and not presentation data. It does not enter `tags`."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0011, source.spec]
}

# ---------------------------------------------------------------------------
# Decision of RFC 0011 (section 6). No source gives success probabilities, so
# information stays unknown.
# ---------------------------------------------------------------------------

decision "refusal_name_form" {
  addresses   = [fr.refusal_name]
  selected    = "step_attribute"
  provisional = true
  why         = "One optional attribute gives the name its own place next to the text, and it needs no new declaration. Residual risks: a misspelled name in one of two scenarios gets no diagnostic, and `kind` has an open list here but a closed list on a screen, a hotspot, an evidence source, and a decision. Measurement: in models with names, count the refusals that occur in several scenarios and the names that differ by mistake. If mistakes are frequent, propose declared refusals."
  cites       = source.rfc_0011

  candidate "step_attribute" {
    dps = [dp.error_kind]
    information { basis = "unknown" }
  }

  candidate "prefix_in_text" {
    dps = [dp.refusal_prefix_in_text]
    information { basis = "unknown" }
  }

  candidate "scenario_id" {
    dps = [dp.refusal_from_scenario_id]
    information { basis = "unknown" }
  }

  candidate "declared_refusal" {
    dps = [dp.declared_refusal_block]
    information { basis = "unknown" }
  }

  candidate "closed_list" {
    dps = [dp.closed_error_kinds]
    information { basis = "unknown" }
  }

  candidate "plain_kind" {
    dps = [dp.plain_kind_on_step]
    information { basis = "unknown" }
  }

  candidate "lifecycle_too" {
    dps = [dp.error_kind_on_lifecycle]
    information { basis = "unknown" }
  }
}

dp "refusal_prefix_in_text" {
  controls       = [fr.refusal_name]
  responsibility = "A convention without a language change: `error = \"insufficient_funds: The withdrawal exceeds the balance.\"`."
  decision       = "rejected"
  why            = "One value then controls the name and the text. A new wording can break the name, no rule checks it, and the domain expert reads a machine label."
  origin         = "source"
  cites          = [source.issue_1, source.rfc_0011]
}

dp "refusal_from_scenario_id" {
  controls       = [fr.refusal_name]
  responsibility = "A tool uses the scenario ID as the name of the refusal."
  decision       = "rejected"
  why            = "The ID names an example, not a refusal. Two scenarios can show one refusal, one scenario can have several error steps, and a rename of the example then changes the API."
  origin         = "source"
  cites          = source.rfc_0011
}

dp "declared_refusal_block" {
  controls       = [fr.refusal_name]
  responsibility = "A refusal block in the catalog, and an error step that refers to it by an exact lookup."
  decision       = "rejected"
  why            = "It finds a misspelled name, but each refusal then needs a declaration before a scenario can state it, `error` gets a second value form, and an owner of the block is necessary. No evidence shows that the check is worth this cost. A later revision can add it."
  origin         = "source"
  cites          = source.rfc_0011
}

dp "closed_error_kinds" {
  controls       = [fr.refusal_name]
  responsibility = "A closed list of error kinds that the language defines, with `EM008` for another value."
  decision       = "rejected"
  why            = "Refusals are words of the business domain, so the language cannot list them. `case` already gives the closed list of the kinds of rules."
  origin         = "source"
  cites          = source.rfc_0011
}

dp "plain_kind_on_step" {
  controls       = [fr.refusal_name]
  responsibility = "The attribute name `kind` in place of `error_kind`."
  decision       = "rejected"
  why            = "The IR uses `kind` for the block kind, and a step already has it there. The name also does not say that the value belongs to the error."
  origin         = "source"
  cites          = [source.issue_1, source.rfc_0011]
}

dp "error_kind_on_lifecycle" {
  controls       = [fr.refusal_name]
  responsibility = "`error_kind` on an error step and also on an `invalid_transition`, so that both name one refusal."
  decision       = "rejected"
  why            = "An invalid transition already has a stable name, its ID. Two equal strings would state a link that no lookup checks, and the two statements can disagree without a diagnostic. A link needs a reference and its own proposal."
  origin         = "source"
  cites          = source.rfc_0011
}
