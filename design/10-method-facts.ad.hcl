# Level 1 branch of RFC 0007 (Method Facts in the Model), v0.8.0.
#
# RFC 0007 section 6.5 orders these DPs in one lower triangular mapping with
# the RFC 0004 DPs. Most of them are siblings of FR1 to FR10 under the root
# control. FRA2 and FRA3 are the exception. RFC 0007 section 6.4 calls their
# link to the pattern grammar "a parent and child link, not a new coupling".
# Thus they are children of the scenario table (RFC 0004 DP7.3), and file 20
# holds their blocks, their cells, and their decisions. The cells between
# DPA2 or DPA3 and the level 1 requirements stay in this file.
# This file also holds the proposed RFC 0003 answer link as an alternative
# control of the open-record requirement. The answer link requirement is a
# child of that control, so it applies only when the proposal is selected.

# ---------------------------------------------------------------------------
# Needs
# ---------------------------------------------------------------------------

need "case_counts" {
  statement   = "A coverage count is a count, not a judgment. Each scenario states its case."
  why         = "Item L4 and tool report T4 of the skill design."
  stakeholder = stakeholder.method_skill_authors
  origin      = "source"
  cites       = source.rfc_0007
}

need "typed_behavior_scenarios" {
  statement   = "Each observable behavior of a view and of an automation has a typed scenario: an empty start, an issued command, and no issued command."
  why         = "Items L8 and L9, and items 7 and 8 of the gap report."
  stakeholder = stakeholder.method_skill_authors
  origin      = "source"
  cites       = source.rfc_0007
}

need "stream_facts" {
  statement   = "The model holds the identity and the lifecycle of each stream, so that each rejection scenario has a source in the model."
  why         = "Items L2 and L3."
  stakeholder = stakeholder.domain_experts
  origin      = "source"
  cites       = source.rfc_0007
}

need "evidence_trail" {
  statement   = "A reader finds why an element exists, where its evidence is, and how certain it is."
  why         = "Items L5 and L6."
  stakeholder = stakeholder.review_teams
  origin      = "source"
  cites       = source.rfc_0007
}

need "record_handoff" {
  statement   = "A skill hands work to another model part through a record in the model, never by the name of a skill."
  why         = "Item L7 and design rule 4 of the skill design."
  stakeholder = stakeholder.method_skill_authors
  origin      = "source"
  cites       = source.rfc_0007
}

need "field_lineage" {
  statement   = "A reader finds where each field value comes from, and which fields link and deduplicate outside facts."
  why         = "Items L1 and L10."
  stakeholder = stakeholder.domain_experts
  origin      = "source"
  cites       = source.rfc_0007
}

need "keep_v070" {
  statement   = "Every v0.7.0 model and every v0.7.0 control stays as it is."
  why         = "RFC 0007 states this need as the constraints C2, C5, and C7. It is a real limit on every acceptable design. It is not a requirement that was moved out of the matrix."
  stakeholder = stakeholder.model_authors
  origin      = "source"
  cites       = source.rfc_0007
}

# ---------------------------------------------------------------------------
# Requirements and selected controls
# ---------------------------------------------------------------------------

fr "scenario_case" {
  alias      = "RFC 0007 FRA1"
  parent     = dp.explicit_controls
  need       = need.case_counts
  statement  = "Each scenario can state one business case from a closed list that fits its form."
  bounded_by = [constraint.additive_v080, constraint.v070_controls_stay, constraint.no_new_judgment_signal]
  origin     = "source"
  cites      = source.rfc_0007

  criterion "closed_case_list" {
    statement = "A scenario states at most one case from the closed group that its form selects."
    origin    = "source"
    cites     = source.rfc_0007
  }

  criterion "case_edit_isolated" {
    statement = "A case edit changes the diagnostics of that scenario only."
    origin    = "source"
    cites     = source.rfc_0007
  }
}

dp "case_list" {
  alias          = "RFC 0007 DPA1"
  controls       = [fr.scenario_case]
  responsibility = <<-EOT
    `scenario.case` with two closed groups. The command cases are `happy_path`,
    `variant`, `refused_input`, `state_violation`, `business_duplicate`,
    `limit`, `authorization`, `alternative_path`, `external_failure`, and
    `compensation`. The read model cases are `appear`, `change`, and
    `disappear`. The form of the scenario selects the group. A case from the
    wrong group is `EM304`. No rule reads the steps, and no tool infers a case.
  EOT
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0007, source.spec]
}

fr "stream_identity" {
  alias      = "RFC 0007 FRB1"
  parent     = dp.explicit_controls
  need       = need.stream_facts
  statement  = "An aggregate can name the type of its stream identity."
  bounded_by = [constraint.additive_v080, constraint.exact_lookup]
  origin     = "source"
  cites      = source.rfc_0007

  criterion "identity_field_required" {
    statement = "If an aggregate names an identity, each event that declares the aggregate carries a top-level field whose type is the identity field type, or the model fails with `EM018`. A built-in type string or a subfield does not count."
    origin    = "source"
    cites     = [source.rfc_0007, source.spec]
  }
}

dp "aggregate_identity" {
  alias          = "RFC 0007 DPB1"
  controls       = [fr.stream_identity]
  responsibility = "`aggregate.identity` names a field type. `EM018` makes an exact comparison of field types."
  decision       = "selected"
  owns_state     = [state.stream_identities]
  origin         = "source"
  cites          = [source.rfc_0007, source.spec]
}

fr "stream_lifecycle" {
  alias      = "RFC 0007 FRB2"
  parent     = dp.explicit_controls
  need       = need.stream_facts
  statement  = "Each aggregate can have one lifecycle with states, valid transitions, invalid transitions with reasons, end states, and paths."
  bounded_by = [constraint.additive_v080, constraint.exact_lookup, constraint.v070_controls_stay]
  origin     = "source"
  cites      = source.rfc_0007

  criterion "lifecycle_resolves" {
    statement = "Each lifecycle reference resolves exactly. `EM017` rejects contradictions."
    origin    = "source"
    cites     = [source.rfc_0007, source.spec]
  }
}

dp "lifecycle_block" {
  alias          = "RFC 0007 DPB2"
  controls       = [fr.stream_lifecycle]
  responsibility = <<-EOT
    A top-level `lifecycle` block with `state`, `transition`, and
    `invalid_transition` blocks. Typed references name the aggregate, the
    commands, and the events. A transition uses `before` and `after`, not `from`
    and `to`, so no transition enters the edge list. `before = []` starts the
    stream, and `end = true` ends it. The `path` of a state is `main`, `cancel`,
    `failure`, or `compensation`. `EM017` rejects a second lifecycle for one
    aggregate, a lifecycle without a state, an empty `events` list, an empty
    `before` list of an invalid transition, one state and command pair that is
    both valid and invalid, and a transition event of another aggregate.
  EOT
  decision       = "selected"
  owns_state     = [state.lifecycles]
  origin         = "source"
  cites          = [source.rfc_0007, source.spec]
}

fr "element_evidence" {
  alias      = "RFC 0007 FRC1"
  parent     = dp.explicit_controls
  need       = need.evidence_trail
  statement  = "Each attach target can carry evidence with a source, a location, and a certainty."
  bounded_by = [constraint.additive_v080, constraint.no_new_judgment_signal]
  origin     = "source"
  cites      = source.rfc_0007

  criterion "evidence_recorded" {
    statement = "An evidence record names one attach target and its certainty. It names its source for `\"stated\"` and `\"implied\"` certainty, and it can state a location inside the source."
    origin    = "source"
    cites     = [source.rfc_0007, source.spec]
  }

  criterion "certainty_edit_isolated" {
    statement = "A certainty edit changes only that record."
    origin    = "source"
    cites     = source.rfc_0007
  }
}

dp "evidence_records" {
  alias          = "RFC 0007 DPC1"
  controls       = [fr.element_evidence]
  responsibility = <<-EOT
    Top-level `evidence_source` and `evidence` records that use the attach
    pattern of `hotspot`. The kind of a source is `document`, `code`,
    `application`, or `person`. The certainty is `stated`, `implied`, or
    `assumed`. A `stated` or `implied` record without a `source` is `EM000`.
  EOT
  decision       = "selected"
  owns_state     = [state.evidence]
  origin         = "source"
  cites          = [source.rfc_0007, source.spec]
}

fr "decision_records" {
  alias      = "RFC 0007 FRC2"
  parent     = dp.explicit_controls
  need       = need.evidence_trail
  statement  = "A decision states a choice or an accepted debt, with a reason."
  bounded_by = [constraint.additive_v080, constraint.no_new_judgment_signal]
  origin     = "source"
  cites      = source.rfc_0007

  criterion "choice_with_reason" {
    statement = "A decision record holds a statement and a reason, and names one target, one workflow, or the whole model."
    origin    = "source"
    cites     = source.rfc_0007
  }

  criterion "policy_unchanged" {
    statement = "A decision never changes diagnostic policy."
    origin    = "source"
    cites     = source.rfc_0007
  }
}

dp "decision_record" {
  alias          = "RFC 0007 DPC2"
  controls       = [fr.decision_records]
  responsibility = <<-EOT
    The top-level `decision` record owns its content, a non-empty `statement`
    and a non-empty `reason`. Its kind is `choice` or `accepted_debt`, and
    `choice` when omitted. Only an accepted debt can name one judgment code from
    `EM401` to `EM406` in `signal`. The record has at most one attach target,
    and a hotspot is not a legal target. Hotspots and evidence refer to it, but
    it never controls status or severity.
  EOT
  decision       = "selected"
  owns_state     = [state.decisions]
  origin         = "source"
  cites          = [source.rfc_0007, source.spec]
}

fr "open_record_kinds" {
  alias      = "RFC 0007 FRC3"
  parent     = dp.explicit_controls
  need       = [need.evidence_trail, need.record_handoff]
  statement  = "Each open record states its kind, its category, the offered answers, and the part of the model that a request concerns."
  bounded_by = [constraint.additive_v080, constraint.no_new_judgment_signal]
  origin     = "source"
  cites      = source.rfc_0007

  criterion "record_kind_stated" {
    statement = "A hotspot can state `kind`, `category`, `options`, and `concerns`. The effective kind is `question` when `kind` is omitted."
    origin    = "source"
    cites     = [source.rfc_0007, source.spec]
  }

  criterion "status_controls_signal" {
    statement = "Status alone controls `EM406`."
    origin    = "source"
    cites     = source.rfc_0007
  }
}

dp "hotspot_attributes" {
  alias          = "RFC 0007 DPC3"
  controls       = [fr.open_record_kinds]
  responsibility = <<-EOT
    The hotspot attributes `kind`, `category`, `options`, and `concerns`. The
    kind is `question`, `assumption`, or `request`, and `question` when omitted.
    The category is `action`, `data`, `next`, `rule`, `example`, `view`, `who`,
    or `time`. `options` holds non-empty strings, without a rule for their
    count. A request must state `concerns`, and another kind must not (`EM000`).
    `concerns` names one part of the model: `event`, `aggregate`, `field_type`,
    `command`, `readmodel`, `screen`, `processor`, `scenario`, `workflow`,
    `board`, `chapter`, `actor`, `lifecycle`, or `field_source`. No rule infers
    status from these attributes.
  EOT
  decision       = "selected"
  owns_state     = [state.hotspot_kinds]
  origin         = "source"
  cites          = [source.rfc_0007, source.spec]
}

dp "hotspot_answer_link" {
  alias          = "RFC 0007 DPC3 with RFC 0003"
  controls       = [fr.open_record_kinds]
  responsibility = "The v0.8.0 hotspot attributes, plus an optional `resolution = decision.<id>` link. The decision owns the answer in `statement` and its explanation in `reason`. The link is legal in either status and never changes status."
  decision       = "proposed"
  why            = "RFC 0003 is a proposal and is not part of the released language. The language owner selected one linked decision per hotspot answer. Establish decision identities first, then link hotspots to them. Status can change independently."
  origin         = "source"
  cites          = [source.rfc_0003, source.rfc_0007]
}

fr "answer_link" {
  alias      = "RFC 0003 FR2"
  parent     = dp.hotspot_answer_link
  need       = need.evidence_trail
  statement  = "Each hotspot can retain a link to its answer in either status."
  bounded_by = [constraint.exact_lookup]
  origin     = "source"
  cites      = [source.rfc_0003, source.rfc_0007]

  criterion "answer_owner_link" {
    statement = "An open or a resolved hotspot can link to the decision that owns its answer. A status change keeps the link."
    origin    = "source"
    cites     = [source.rfc_0003, source.rfc_0007]
  }
}

dp "resolution_reference" {
  alias          = "RFC 0003 DP2"
  controls       = [fr.answer_link]
  responsibility = "An optional exact decision reference in the hotspot attribute `resolution`, with no status inference."
  decision       = "proposed"
  origin         = "source"
  cites          = source.rfc_0003
}

influence {
  from             = [dp.resolution_reference]
  to               = fr.answer_link
  effect           = "material"
  mechanism        = "The `resolution` reference holds the link. It is legal in either status, so a reopened hotspot keeps it."
  mechanism_source = "source"
  source           = "Section 6, FR2 under DP2"
  cites            = source.rfc_0003
}

influence {
  from             = [dp.decision_record]
  to               = fr.answer_link
  effect           = "material"
  mechanism        = "A rename or a removal of a decision breaks its links. A change of the decision text preserves them."
  mechanism_source = "source"
  source           = "Section 6, FR2 under DP0"
  cites            = source.rfc_0003
}

fr "field_sources" {
  alias      = "RFC 0007 FRD1"
  parent     = dp.explicit_controls
  need       = need.field_lineage
  statement  = "A workflow can state copies and conversions between fields along its canonical edges."
  bounded_by = [constraint.additive_v080, constraint.exact_lookup, constraint.source_only_authority]
  origin     = "source"
  cites      = source.rfc_0007

  criterion "sources_along_edges" {
    statement = "Each input element connects to the target element by one canonical edge of the workflow, from the input to the target, or the field source is `EM202`. References reach nested fields and fields inside list items."
    origin    = "source"
    cites     = [source.rfc_0007, source.spec]
  }

  criterion "no_formulas" {
    statement = "The language adds no executable formulas and no row selectors."
    origin    = "source"
    cites     = source.rfc_0007
  }
}

dp "field_source_block" {
  alias          = "RFC 0007 DPD1"
  controls       = [fr.field_sources]
  responsibility = <<-EOT
    The field reference form `<element>.field.<name>` with nested subfields, and
    the workflow-local `field_source` block with `inputs`, `target`, and a
    `description` of the conversion. Lookup is exact at each level, and an index
    or a splat step is `EM101`. The owning elements determine the required edge.
    `EM202` rejects an empty `inputs` list, an input without a canonical edge to
    the target, several inputs for a field of an event or a command, and a
    second source for one target. The IR keeps the path and the stated
    conversion.
  EOT
  decision       = "selected"
  owns_state     = [state.field_sources]
  origin         = "source"
  cites          = [source.rfc_0007, source.spec]
}

fr "key_flags" {
  alias      = "RFC 0007 FRD2"
  parent     = dp.explicit_controls
  need       = need.field_lineage
  statement  = "A field can state that it is a correlation key or a deduplication key."
  bounded_by = [constraint.additive_v080]
  origin     = "source"
  cites      = source.rfc_0007

  criterion "flags_stated" {
    statement = "A `field` or `subfield` can set `correlation_key` and `deduplication_key`, and no rule infers one."
    origin    = "source"
    cites     = [source.rfc_0007, source.spec]
  }
}

dp "key_flags" {
  alias          = "RFC 0007 DPD2"
  controls       = [fr.key_flags]
  responsibility = "Two flags, `correlation_key` and `deduplication_key`, on `field` and `subfield`. No rule reads them."
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0007, source.spec]
}

# ---------------------------------------------------------------------------
# Influences inside the RFC 0007 branch (section 6.3).
# Range: accepted edits of structurally valid models.
# ---------------------------------------------------------------------------

influence {
  from             = [dp.case_list]
  to               = fr.scenario_case
  effect           = "material"
  mechanism        = "The value comes from a closed list. The form of the scenario selects the group of values."
  mechanism_source = "source"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.aggregate_identity]
  to               = fr.stream_identity
  effect           = "material"
  mechanism        = "`EM018` compares the identity type with the field types of each event of the aggregate."
  mechanism_source = "source"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.lifecycle_block]
  to               = fr.stream_lifecycle
  effect           = "material"
  mechanism        = "Typed references name the aggregate, the commands, and the events. `EM017` rejects contradictions."
  mechanism_source = "source"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.evidence_records]
  to               = fr.element_evidence
  effect           = "material"
  mechanism        = "Evidence records use the attach pattern of `hotspot` and hold the source, the location, and the certainty."
  mechanism_source = "source"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.decision_record]
  to               = fr.decision_records
  effect           = "material"
  mechanism        = "The record owns its statement and reason. Other records refer to it without control of status or severity."
  mechanism_source = "source"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.hotspot_attributes]
  to               = fr.open_record_kinds
  effect           = "material"
  mechanism        = "The hotspot attributes state the kind, the category, the options, and the concerns. No rule infers status from them."
  mechanism_source = "source"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.hotspot_answer_link]
  to               = fr.open_record_kinds
  effect           = "material"
  mechanism        = "The hotspot attributes state the kind and the request. The exact `resolution` reference keeps one owner for the answer, and no rule infers status from it."
  mechanism_source = "source"
  cites            = [source.rfc_0003, source.rfc_0007]
}

# Cells of the proposed RFC 0003 answer link that RFC 0003 states.
# Other cells of dp.hotspot_answer_link stay absent.

influence {
  from             = [dp.hotspot_answer_link]
  to               = fr.determinism
  effect           = "material"
  mechanism        = "The formatter places `resolution` in the relationships group, directly before `on`. The hotspot IR owns an optional qualified decision ID in `resolution`."
  mechanism_source = "source"
  source           = "Section 4, Formatter and Typed IR and Consumers"
  cites            = source.rfc_0003
}

influence {
  from    = [dp.hotspot_answer_link]
  to      = fr.team_policy
  effect  = "none"
  because = "`EM406` stays controlled only by effective status. Profile severity stays unchanged."
  source  = "Section 4, Validation"
  under   = context.accepted_edits
  cites   = source.rfc_0003
}

influence {
  from    = [dp.hotspot_answer_link]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "The language adds no workflow, event, scenario, or flow edge as a side effect. The link changes no causal edge."
  source  = "Section 2, and section 4, Typed IR and Consumers"
  under   = context.accepted_edits
  cites   = source.rfc_0003
}

influence {
  from    = [dp.hotspot_answer_link]
  to      = fr.workshop_records
  effect  = "none"
  because = "The language adds no workflow, event, scenario, or flow edge as a side effect. The link changes no causal edge, workflow status, chapter membership, or event contract."
  source  = "Section 2, and section 4, Typed IR and Consumers"
  under   = context.accepted_edits
  cites   = source.rfc_0003
}

influence {
  from    = [dp.hotspot_answer_link]
  to      = fr.decision_records
  effect  = "none"
  because = "A decision does not reference a hotspot through `on`. The answer link runs from hotspot to decision, not in both directions."
  source  = "Section 2, rule 8"
  under   = context.accepted_edits
  cites   = source.rfc_0003
}

influence {
  from             = [dp.field_source_block]
  to               = fr.field_sources
  effect           = "material"
  mechanism        = "Lookup is exact at each level. The owning elements determine the required edge. The IR keeps the path and the stated conversion."
  mechanism_source = "source"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.key_flags]
  to               = fr.key_flags
  effect           = "material"
  mechanism        = "Two flags on `field` and `subfield` state the role of the field."
  mechanism_source = "source"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.lifecycle_block, dp.field_source_block]
  to               = fr.decision_records
  effect           = "material"
  mechanism        = "Lifecycle parts and field references are attach targets. A rename or a removal of a state, a transition, or a field breaks each record that names it (`EM102`). The meaning of the record does not change."
  mechanism_source = "source"
  source           = "Section 6.3, FRC2 row"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.lifecycle_block, dp.field_source_block]
  to               = fr.open_record_kinds
  effect           = "material"
  mechanism        = "Lifecycle parts and field references are attach targets. A rename or a removal of a state, a transition, or a field breaks each hotspot that names it (`EM102`)."
  mechanism_source = "source"
  source           = "Section 6.3, FRC3 row"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.decision_record]
  to               = fr.open_record_kinds
  effect           = "material"
  mechanism        = "A hotspot can name a decision in `on`, and with RFC 0003 also in `resolution`. A rename or a removal of that decision breaks each unrepaired reference. An edit of the statement of the decision changes the displayed answer, not the hotspot status."
  mechanism_source = "source"
  source           = "Section 6.3, FRC3 under DPC2"
  cites            = [source.rfc_0007, source.rfc_0003]
}

influence {
  from             = [dp.lifecycle_block, dp.field_source_block, dp.decision_record]
  to               = fr.element_evidence
  effect           = "material"
  mechanism        = "Lifecycle parts, field references, and decisions are attach targets of evidence. A rename or a removal breaks each evidence record that names the target (`EM102`)."
  mechanism_source = "source"
  source           = "Section 6.3, FRC1 row"
  cites            = source.rfc_0007
}

influence {
  from    = [dp.empty_history_mark, dp.dispatch_steps]
  to      = fr.scenario_case
  effect  = "none"
  because = "The count of `when` steps alone selects the form, and the form selects the group of case values. `empty_history` and a `then` command step do not change the count of `when` steps."
  source  = "Section 6.3, zero FRA1 under DPA2 and DPA3"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.aggregate_identity, dp.lifecycle_block, dp.field_source_block, dp.key_flags, dp.decision_record, dp.hotspot_attributes, dp.evidence_records]
  to      = fr.scenario_case
  effect  = "none"
  because = "No scenario rule reads a lifecycle, an identity, a field source, a key flag, or a record."
  source  = "Section 6.3, FRA rows, and section 6.5, Parts A, B, and D do not depend on each other"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.case_list, dp.dispatch_steps, dp.aggregate_identity, dp.lifecycle_block, dp.field_source_block, dp.key_flags, dp.decision_record, dp.hotspot_attributes, dp.evidence_records]
  to      = fr.empty_view_history
  effect  = "none"
  because = "The mark replaces only the minimum count of `given` steps of a view scenario. No case value, dispatch step, stream fact, field fact, or record changes that count."
  source  = "Section 6.3, FRA2 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.case_list, dp.empty_history_mark, dp.aggregate_identity, dp.lifecycle_block, dp.field_source_block, dp.key_flags, dp.decision_record, dp.hotspot_attributes, dp.evidence_records]
  to      = fr.dispatch_assertions
  effect  = "none"
  because = "The dispatch rules read the `when` target and the `then` command step only. No case value, history mark, stream fact, field fact, or record changes them."
  source  = "Section 6.3, FRA3 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.lifecycle_block, dp.field_source_block, dp.key_flags, dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.decision_record, dp.hotspot_attributes, dp.evidence_records]
  to      = fr.stream_identity
  effect  = "none"
  because = "`EM018` compares the identity type with the event fields of one aggregate. Parts A, B, and D do not depend on each other, and records only refer to other parts."
  source  = "Section 6.3, FRB1 row, and section 6.5"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.aggregate_identity]
  to      = fr.stream_lifecycle
  effect  = "none"
  because = "A lifecycle names its aggregate, not the identity of the aggregate. No lifecycle rule reads `identity`."
  source  = "Section 6.3, zero FRB2 under DPB1"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.field_source_block, dp.key_flags, dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.decision_record, dp.hotspot_attributes, dp.evidence_records]
  to      = fr.stream_lifecycle
  effect  = "none"
  because = "No lifecycle rule reads a field source, a key flag, a scenario fact, or a record. Records refer to lifecycle parts, not the reverse."
  source  = "Section 6.3, FRB2 row, and section 6.5"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.aggregate_identity, dp.lifecycle_block, dp.key_flags, dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.decision_record, dp.hotspot_attributes, dp.evidence_records]
  to      = fr.field_sources
  effect  = "none"
  because = "`EM202` reads the field references and the canonical edges of the workflow only. No stream fact, key flag, scenario fact, or record changes them."
  source  = "Section 6.3, FRD1 row, and section 6.5"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.aggregate_identity, dp.lifecycle_block, dp.field_source_block, dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.decision_record, dp.hotspot_attributes, dp.evidence_records]
  to      = fr.key_flags
  effect  = "none"
  because = "The flags are two attributes that no rule reads. No other new control writes them."
  source  = "Section 6.3, FRD2 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.hotspot_attributes]
  to      = fr.decision_records
  effect  = "none"
  because = "A decision on a hotspot is `EM101` for every kind of hotspot."
  source  = "Section 6.3, zero FRC2 under DPC3"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.aggregate_identity, dp.key_flags, dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.evidence_records]
  to      = fr.decision_records
  effect  = "none"
  because = "A decision cannot attach to an identity type, a key flag, or a scenario fact. Evidence refers to decisions, and no decision rule reads evidence."
  source  = "Section 6.3, FRC2 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.aggregate_identity, dp.key_flags, dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.evidence_records]
  to      = fr.open_record_kinds
  effect  = "none"
  because = "No hotspot rule reads an identity type, a key flag, a scenario fact, or an evidence record."
  source  = "Section 6.3, FRC3 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.hotspot_attributes]
  to      = fr.element_evidence
  effect  = "none"
  because = "Evidence can attach to every kind of hotspot."
  source  = "Section 6.3, zero FRC1 under DPC3"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.aggregate_identity, dp.key_flags, dp.case_list, dp.empty_history_mark, dp.dispatch_steps]
  to      = fr.element_evidence
  effect  = "none"
  because = "No evidence rule reads an identity type, a key flag, or a scenario fact."
  source  = "Section 6.3, FRC1 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

# ---------------------------------------------------------------------------
# Cross-branch influences between RFC 0007 and RFC 0004 (section 6.4).
# First: new controls on v0.7.0 requirements.
# ---------------------------------------------------------------------------

influence {
  from    = [dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.typed_integrity
  effect  = "none"
  because = "The new reference forms did not resolve in v0.7.0, and each lookup is exact. Thus no existing resolution changes. `EM018` changes no resolution, no type binding, and no literal comparison."
  source  = "Section 6.4, first table, FR1 row, probes Q10 to Q12"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.board_story
  effect  = "none"
  because = "No new control reads or writes `board`."
  source  = "Section 6.4, first table, FR2 row"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.chapter_grouping
  effect  = "none"
  because = "No new control reads or writes `chapter`."
  source  = "Section 6.4, first table, FR3 row"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.file_layout
  effect  = "none"
  because = "Each new top-level block has an IR sort key by ID. Field sources sort by the text of the target reference. No key uses a file name or a block position."
  source  = "Section 6.4, first table, FR4 row"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.team_policy
  effect  = "none"
  because = "RFC 0007 adds no judgment code. `decision.signal` and the hotspot attributes never change a severity. `EM406` reads only the effective status."
  source  = "Section 6.4, first table, FR5 row"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.literal_titles
  effect  = "none"
  because = "Each new block has an optional literal title."
  source  = "Section 6.4, first table, FR6 row"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.case_list]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "No case rule reads the steps. A case edit cannot break the steps."
  source  = "Section 6.4, first table, FR7 row, and section 6.7, FRA1 alternatives"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "These controls add no element, no flow edge, and no scenario step. The `before` and `after` attributes of a transition do not enter the edge list. A field source reads the canonical edges but does not change them."
  source  = "Section 6.4, first table, FR7 row, and FR10 reason"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.contract_origin
  effect  = "none"
  because = "No new rule reads the `external` flag. The key flags state a role of a field, not the origin of a contract."
  source  = "Section 6.4, first table, FR8 row"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from             = [dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to               = fr.determinism
  effect           = "material"
  mechanism        = "Each new attribute needs a place in the formatter order, and each new IR list needs a sort key. The formatter and the IR order follow the language."
  mechanism_source = "source"
  source           = "Section 6.4, first table, FR9 row"
  cites            = source.rfc_0007
}

influence {
  from    = [dp.case_list, dp.empty_history_mark, dp.dispatch_steps, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.workshop_records
  effect  = "none"
  because = "No new block has `from` or `to`, a board entry, a chapter entry, or a scenario effect. The `before` and `after` attributes of a transition do not enter the edge list."
  source  = "Section 6.4, first table, FR10 row"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

# Second: v0.7.0 controls on new requirements.

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag]
  to      = fr.scenario_case
  effect  = "none"
  because = "The board, the chapters, the file layout, the profile, the titles, and the `external` flag enter no new rule. Constraint C5 keeps these controls as they are."
  source  = "Section 6.4, second table, columns DP2 to DP6 and DP8"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag]
  to      = fr.empty_view_history
  effect  = "none"
  because = "The board, the chapters, the file layout, the profile, the titles, and the `external` flag enter no new rule. Constraint C5 keeps these controls as they are."
  source  = "Section 6.4, second table, columns DP2 to DP6 and DP8"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag]
  to      = fr.dispatch_assertions
  effect  = "none"
  because = "The board, the chapters, the file layout, the profile, the titles, and the `external` flag enter no new rule. Constraint C5 keeps these controls as they are."
  source  = "Section 6.4, second table, columns DP2 to DP6 and DP8"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag]
  to      = fr.stream_identity
  effect  = "none"
  because = "The board, the chapters, the file layout, the profile, the titles, and the `external` flag enter no new rule. Constraint C5 keeps these controls as they are."
  source  = "Section 6.4, second table, columns DP2 to DP6 and DP8"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag]
  to      = fr.stream_lifecycle
  effect  = "none"
  because = "The board, the chapters, the file layout, the profile, the titles, and the `external` flag enter no new rule. Constraint C5 keeps these controls as they are."
  source  = "Section 6.4, second table, columns DP2 to DP6 and DP8"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag]
  to      = fr.element_evidence
  effect  = "none"
  because = "The board, the chapters, the file layout, the profile, the titles, and the `external` flag enter no new rule. Constraint C5 keeps these controls as they are."
  source  = "Section 6.4, second table, columns DP2 to DP6 and DP8"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag]
  to      = fr.decision_records
  effect  = "none"
  because = "The board, the chapters, the file layout, the profile, the titles, and the `external` flag enter no new rule. Constraint C5 keeps these controls as they are."
  source  = "Section 6.4, second table, columns DP2 to DP6 and DP8"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag]
  to      = fr.open_record_kinds
  effect  = "none"
  because = "The board, the chapters, the file layout, the profile, the titles, and the `external` flag enter no new rule. Constraint C5 keeps these controls as they are."
  source  = "Section 6.4, second table, columns DP2 to DP6 and DP8"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag]
  to      = fr.field_sources
  effect  = "none"
  because = "The board, the chapters, the file layout, the profile, the titles, and the `external` flag enter no new rule. Constraint C5 keeps these controls as they are."
  source  = "Section 6.4, second table, columns DP2 to DP6 and DP8"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag]
  to      = fr.key_flags
  effect  = "none"
  because = "The board, the chapters, the file layout, the profile, the titles, and the `external` flag enter no new rule. Constraint C5 keeps these controls as they are."
  source  = "Section 6.4, second table, columns DP2 to DP6 and DP8"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.dispatch_assertions
  effect           = "material"
  mechanism        = "The command target of a `then` step uses the exact lookup of the namespace."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP1 column"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.stream_identity
  effect           = "material"
  mechanism        = "`EM018` compares the field types of the namespace."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP1 column"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.stream_lifecycle
  effect           = "material"
  mechanism        = "Lifecycle references to the aggregate, the commands, and the events use the exact lookup of the namespace."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP1 column"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.element_evidence
  effect           = "material"
  mechanism        = "Attach targets and sources of evidence use the exact lookup of the namespace."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP1 column"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.decision_records
  effect           = "material"
  mechanism        = "The attach target of a decision uses the exact lookup of the namespace."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP1 column"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.open_record_kinds
  effect           = "material"
  mechanism        = "The attach target of a hotspot uses the exact lookup of the namespace. `concerns` is a value from a closed list, not a reference."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP1 column"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.field_sources
  effect           = "material"
  mechanism        = "Field references use the exact lookup of the namespace at each level."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP1 column"
  cites            = source.rfc_0007
}

influence {
  from    = [dp.qualified_namespace]
  to      = fr.scenario_case
  effect  = "none"
  because = "A case is a value from a closed list, not a reference."
  source  = "Section 6.4, second table, FRA1 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.qualified_namespace]
  to      = fr.empty_view_history
  effect  = "none"
  because = "The mark is a Boolean value, not a reference."
  source  = "Section 6.4, second table, FRA2 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.qualified_namespace]
  to      = fr.key_flags
  effect  = "none"
  because = "The flags are Boolean values, not references."
  source  = "Section 6.4, second table, FRD2 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from             = [dp.pattern_grammar]
  to               = fr.scenario_case
  effect           = "material"
  mechanism        = "The workflow keyword and the form of the scenario select the group of case values."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP7 column"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.pattern_grammar]
  to               = fr.field_sources
  effect           = "material"
  mechanism        = "The canonical edges of the pattern decide which field sources are valid."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP7 column"
  cites            = source.rfc_0007
}

influence {
  from    = [dp.pattern_grammar]
  to      = fr.stream_lifecycle
  effect  = "none"
  because = "No lifecycle rule compares a transition with flow edges. The separate comparison reports read both declarations and do not change their validity."
  source  = "Section 6.4, second table, FRB2 row"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.pattern_grammar]
  to      = fr.stream_identity
  effect  = "none"
  because = "`EM018` compares field types of events. It does not read the workflow pattern."
  source  = "Section 6.4, second table, FRB1 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.pattern_grammar]
  to      = fr.element_evidence
  effect  = "none"
  because = "Evidence attaches to elements and records. No evidence rule reads the workflow pattern."
  source  = "Section 6.4, second table, FRC1 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.pattern_grammar]
  to      = fr.decision_records
  effect  = "none"
  because = "A decision attaches to one target, one workflow, or the whole model. No decision rule reads the workflow pattern."
  source  = "Section 6.4, second table, FRC2 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.pattern_grammar]
  to      = fr.open_record_kinds
  effect  = "none"
  because = "No hotspot rule reads the workflow pattern."
  source  = "Section 6.4, second table, FRC3 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.pattern_grammar]
  to      = fr.key_flags
  effect  = "none"
  because = "No rule reads the key flags, and the workflow pattern does not set them."
  source  = "Section 6.4, second table, FRD2 row"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from             = [dp.workshop_record_blocks]
  to               = fr.element_evidence
  effect           = "material"
  mechanism        = "The attach target set of `evidence` is the set of `hotspot.on`, plus the new forms. A change of the hotspot attach targets changes where evidence can attach."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP10 column"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.workshop_record_blocks]
  to               = fr.decision_records
  effect           = "material"
  mechanism        = "The attach target set of `decision` is the set of `hotspot.on`, plus the new forms. A change of the hotspot attach targets changes where a decision can attach."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP10 column"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.workshop_record_blocks]
  to               = fr.open_record_kinds
  effect           = "material"
  mechanism        = "The new hotspot attributes extend the `hotspot` block of the workshop records."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP10 column"
  cites            = source.rfc_0007
}

influence {
  from    = [dp.workshop_record_blocks]
  to      = fr.scenario_case
  effect  = "none"
  because = "Scenario facts do not attach to workshop records, and no record changes a scenario."
  source  = "Section 6.4, second table, DP10 column"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.workshop_record_blocks]
  to      = fr.empty_view_history
  effect  = "none"
  because = "Scenario facts do not attach to workshop records, and no record changes a scenario."
  source  = "Section 6.4, second table, DP10 column"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.workshop_record_blocks]
  to      = fr.dispatch_assertions
  effect  = "none"
  because = "Scenario facts do not attach to workshop records, and no record changes a scenario."
  source  = "Section 6.4, second table, DP10 column"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.workshop_record_blocks]
  to      = fr.stream_identity
  effect  = "none"
  because = "Stream facts do not read workshop records."
  source  = "Section 6.4, second table, DP10 column"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.workshop_record_blocks]
  to      = fr.stream_lifecycle
  effect  = "none"
  because = "Stream facts do not read workshop records."
  source  = "Section 6.4, second table, DP10 column"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.workshop_record_blocks]
  to      = fr.field_sources
  effect  = "none"
  because = "Field facts do not read workshop records."
  source  = "Section 6.4, second table, DP10 column"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.workshop_record_blocks]
  to      = fr.key_flags
  effect  = "none"
  because = "Field facts do not read workshop records."
  source  = "Section 6.4, second table, DP10 column"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0007
}

influence {
  from    = [dp.canonical_order]
  to      = fr.scenario_case
  effect  = "none"
  because = "Formatting never changes meaning."
  source  = "Section 6.4, second table, DP9 column"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.canonical_order]
  to      = fr.empty_view_history
  effect  = "none"
  because = "Formatting never changes meaning."
  source  = "Section 6.4, second table, DP9 column"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.canonical_order]
  to      = fr.dispatch_assertions
  effect  = "none"
  because = "Formatting never changes meaning."
  source  = "Section 6.4, second table, DP9 column"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.canonical_order]
  to      = fr.stream_identity
  effect  = "none"
  because = "Formatting never changes meaning."
  source  = "Section 6.4, second table, DP9 column"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.canonical_order]
  to      = fr.stream_lifecycle
  effect  = "none"
  because = "Formatting never changes meaning."
  source  = "Section 6.4, second table, DP9 column"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.canonical_order]
  to      = fr.element_evidence
  effect  = "none"
  because = "Formatting never changes meaning."
  source  = "Section 6.4, second table, DP9 column"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.canonical_order]
  to      = fr.decision_records
  effect  = "none"
  because = "Formatting never changes meaning."
  source  = "Section 6.4, second table, DP9 column"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.canonical_order]
  to      = fr.open_record_kinds
  effect  = "none"
  because = "Formatting never changes meaning."
  source  = "Section 6.4, second table, DP9 column"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.canonical_order]
  to      = fr.field_sources
  effect  = "none"
  because = "Formatting never changes meaning."
  source  = "Section 6.4, second table, DP9 column"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

influence {
  from    = [dp.canonical_order]
  to      = fr.key_flags
  effect  = "none"
  because = "Formatting never changes meaning."
  source  = "Section 6.4, second table, DP9 column"
  under   = context.accepted_edits
  cites   = source.rfc_0007
}

# ---------------------------------------------------------------------------
# Decisions of RFC 0007 (section 6.7) and RFC 0003.
# No source gives success probabilities. Section 6.8 names measurements
# M1 to M5 that can separate the alternatives.
# ---------------------------------------------------------------------------

decision "scenario_case_form" {
  addresses   = [fr.scenario_case]
  selected    = "closed_list"
  provisional = true
  why         = "A count needs a fixed set of values, and a case must not control the steps. Measurement M1: two authors give a case to the same 30 scenarios, and a count shows how often they agree."
  cites       = source.rfc_0007

  candidate "closed_list" {
    dps = [dp.case_list]
    information { basis = "unknown" }
  }

  candidate "free_string" {
    dps = [dp.case_free_string]
    information { basis = "unknown" }
  }

  candidate "case_requires_steps" {
    dps = [dp.case_requires_steps]
    information { basis = "unknown" }
  }
}

dp "case_free_string" {
  controls       = [fr.scenario_case]
  responsibility = "A free string for `case`."
  decision       = "rejected"
  why            = "A count needs a fixed set of values."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "case_requires_steps" {
  controls       = [fr.scenario_case]
  responsibility = "A `case` rule that requires matching steps, for example an `error` step for `refused_input`."
  decision       = "rejected"
  why            = "The case then controls FR7 too, and a case edit can break the steps."
  origin         = "source"
  cites          = source.rfc_0007
}

decision "lifecycle_placement" {
  addresses   = [fr.stream_lifecycle]
  selected    = "top_level_block"
  provisional = true
  why         = "The top-level block keeps the catalog free of references into workflows. Disagreement between lifecycle and flow belongs to separate reports, not to core validity. Measurement M3: run the skill evals for the lifecycle, command, and scenario skills, with the lifecycle in HCL and in a separate file, and record the selection rate and the pass rate."
  cites       = source.rfc_0007

  candidate "top_level_block" {
    dps = [dp.lifecycle_block]
    information { basis = "unknown" }
  }

  candidate "inside_aggregate" {
    dps = [dp.lifecycle_in_aggregate]
    information { basis = "unknown" }
  }

  candidate "single_transition_kind" {
    dps = [dp.single_transition_block]
    information { basis = "unknown" }
  }

  candidate "from_to_names" {
    dps = [dp.transition_from_to]
    information { basis = "unknown" }
  }

  candidate "start_kind" {
    dps = [dp.state_start_kind]
    information { basis = "unknown" }
  }

  candidate "flow_agreement_rule" {
    dps = [dp.lifecycle_flow_rule]
    information { basis = "unknown" }
  }
}

dp "lifecycle_in_aggregate" {
  controls       = [fr.stream_lifecycle]
  responsibility = "`state` and `transition` blocks inside `aggregate`, as the skill design proposes."
  decision       = "rejected"
  why            = "A bounded context then refers to workflow commands. A workflow rename then breaks the catalog, and the catalog no longer comes first in the design order."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "single_transition_block" {
  controls       = [fr.stream_lifecycle]
  responsibility = "One `transition` block kind, where a `reason` attribute selects the invalid form."
  decision       = "rejected"
  why            = "A form that the presence of an attribute selects gives the residual risk that RFC 0005 names. Two block kinds are explicit."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "transition_from_to" {
  controls       = [fr.stream_lifecycle]
  responsibility = "`from` and `to` attributes on a transition."
  decision       = "rejected"
  why            = "These names mean flow edges in every other block."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "state_start_kind" {
  controls       = [fr.stream_lifecycle]
  responsibility = "A `kind = \"start\"` attribute on `state`."
  decision       = "rejected"
  why            = "`before = []` already states the start. One fact stays in one place."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "lifecycle_flow_rule" {
  controls       = [fr.stream_lifecycle]
  responsibility = "`EM017` also rejects a transition that disagrees with the flow edges of its command."
  decision       = "rejected"
  why            = "The language owner selected reports rather than core rejection. Disagreement stays outside `EM017`, and the IR stays available when no other core error exists. FRB2 thus stays independent of flow agreement."
  origin         = "source"
  cites          = [source.rfc_0007, source.spec]
}

decision "evidence_placement" {
  addresses   = [fr.element_evidence]
  selected    = "top_level_records"
  provisional = true
  why         = "A top-level record follows the `hotspot` pattern and can live in its own member file. Measurement M5: ask readers to find the evidence of five elements, with top-level records and with nested blocks, and count correct answers and time."
  cites       = source.rfc_0007

  candidate "top_level_records" {
    dps = [dp.evidence_records]
    information { basis = "unknown" }
  }

  candidate "nested_evidence" {
    dps = [dp.nested_evidence_blocks]
    information { basis = "unknown" }
  }
}

dp "nested_evidence_blocks" {
  controls       = [fr.element_evidence]
  responsibility = "An `evidence` block inside each element, as the skill design proposes."
  decision       = "rejected"
  why            = "It changes the schema of every element."
  origin         = "source"
  cites          = source.rfc_0007
}

decision "decision_scope" {
  addresses   = [fr.decision_records]
  selected    = "owned_record"
  provisional = true
  why         = "A decision names one target, one workflow, or the whole model. It never changes a judgment signal."
  cites       = source.rfc_0007

  candidate "owned_record" {
    dps = [dp.decision_record]
    information { basis = "unknown" }
  }

  candidate "attached_to_hotspot" {
    dps = [dp.decision_on_hotspot]
    information { basis = "unknown" }
  }

  candidate "signal_suppression" {
    dps = [dp.decision_lowers_signal]
    information { basis = "unknown" }
  }
}

dp "decision_on_hotspot" {
  controls       = [fr.decision_records]
  responsibility = "A decision that attaches to a hotspot."
  decision       = "rejected"
  why            = "RFC 0003 gives the hotspot a decision reference. A reverse link adds a dependency without an answer owner."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "decision_lowers_signal" {
  controls       = [fr.decision_records]
  responsibility = "A decision that removes or lowers a judgment signal."
  decision       = "rejected"
  why            = "The decision then controls FR5 policy, and constraint C7 fails."
  origin         = "source"
  cites          = source.rfc_0007
}

decision "open_record_form" {
  addresses   = [fr.open_record_kinds]
  selected    = "hotspot_attributes"
  provisional = true
  why         = "A `kind` value reuses `question`, `on`, `status`, and `EM406`. The released language has no answer link. RFC 0003 proposes it as the `rfc_0003` candidate, and its acceptance and release version stay open."
  cites       = [source.rfc_0007, source.rfc_0003]

  candidate "hotspot_attributes" {
    dps = [dp.hotspot_attributes]
    information { basis = "unknown" }
  }

  candidate "rfc_0003" {
    dps = [dp.hotspot_answer_link, dp.resolution_reference]
    information { basis = "unknown" }
  }

  candidate "request_block" {
    dps = [dp.request_block_kind]
    information { basis = "unknown" }
  }

  candidate "option_count_rule" {
    dps = [dp.option_count_rule]
    information { basis = "unknown" }
  }
}

dp "request_block_kind" {
  controls       = [fr.open_record_kinds]
  responsibility = "A new `request` block kind."
  decision       = "rejected"
  why            = "It repeats `question`, `on`, `status`, and `EM406`. A `kind` value reuses them."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "option_count_rule" {
  controls       = [fr.open_record_kinds]
  responsibility = "A rule that a hotspot offers two or three `options`."
  decision       = "rejected"
  why            = "The count is a rule of how a skill talks to a person. The method contract owns it, not the language."
  origin         = "source"
  cites          = source.rfc_0007
}

decision "field_source_form" {
  addresses   = [fr.field_sources]
  selected    = "workflow_block"
  provisional = true
  why         = "The workflow owns its edges, so it owns the sources along them. Part D has the highest risk, because it adds a new reference form. Measurement M4: give authors a model with field sources, rename one field, and count the broken references that they find without a tool."
  cites       = source.rfc_0007

  candidate "workflow_block" {
    dps = [dp.field_source_block]
    information { basis = "unknown" }
  }

  candidate "field_attribute" {
    dps = [dp.field_source_attribute]
    information { basis = "unknown" }
  }

  candidate "equal_types" {
    dps = [dp.equal_type_sources]
    information { basis = "unknown" }
  }

  candidate "top_level_only" {
    dps = [dp.top_level_field_references]
    information { basis = "unknown" }
  }

  candidate "mapping_strings" {
    dps = [dp.mapping_strings]
    information { basis = "unknown" }
  }

  candidate "name_inference" {
    dps = [dp.name_inferred_sources]
    information { basis = "unknown" }
  }
}

dp "field_source_attribute" {
  controls       = [fr.field_sources]
  responsibility = "A `source` attribute on each field."
  decision       = "rejected"
  why            = "An event belongs to its context, and several workflows can record it. The source of an event field then has no single owner."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "equal_type_sources" {
  controls       = [fr.field_sources]
  responsibility = "Equal types for every source and target."
  decision       = "rejected"
  why            = "A stated conversion can change types or units. Type equality cannot prove that units agree."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "top_level_field_references" {
  controls       = [fr.field_sources]
  responsibility = "Field references to top-level fields only."
  decision       = "rejected"
  why            = "The method traces subfields. Repeated `field` segments keep exact lookup without row selection."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "mapping_strings" {
  controls       = [fr.field_sources]
  responsibility = "`mapping` strings on fields."
  decision       = "rejected"
  why            = "The strings are unchecked, and they invite a formula language against constraint C3."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "name_inferred_sources" {
  controls       = [fr.field_sources]
  responsibility = "The validator infers the source of a field from equal names."
  decision       = "rejected"
  why            = "RFC 0004 removed name inference. The gap report shows that equal names do not prove a source."
  origin         = "source"
  cites          = source.rfc_0007
}

decision "key_flag_form" {
  addresses   = [fr.key_flags]
  selected    = "explicit_flags"
  provisional = true
  why         = "Explicit flags, with no inference and no scenario rule."
  cites       = source.rfc_0007

  candidate "explicit_flags" {
    dps = [dp.key_flags]
    information { basis = "unknown" }
  }

  candidate "inferred_deduplication" {
    dps = [dp.inferred_deduplication_key]
    information { basis = "unknown" }
  }
}

dp "inferred_deduplication_key" {
  controls       = [fr.key_flags]
  responsibility = "The validator infers a deduplication key from an external context."
  decision       = "rejected"
  why            = "The gap report warns against it."
  origin         = "source"
  cites          = source.rfc_0007
}
