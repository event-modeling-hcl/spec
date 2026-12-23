# Level 1 rules of the specification that RFC 0004 and RFC 0007 do not analyze:
# the semantic attributes and the presentation data.
#
# The requirements here come from the specification text. Each new pair states
# its cells against every other pair of level 1. The cells are inferences from
# the rules, because no RFC gives a matrix for them.

# ---------------------------------------------------------------------------
# Requirements and controls
# ---------------------------------------------------------------------------

fr "stated_facts" {
  parent    = dp.explicit_controls
  need      = need.precise_behavior
  statement = "An author can state the contract facts and the trigger facts that a tool cannot infer reliably."
  origin    = "source"
  cites     = source.spec

  criterion "facts_kept_as_stated" {
    statement = "An author can state each semantic attribute of the closed list, and no rule changes a stated value. An omitted optional attribute of the list has no inferred value. The screen attributes `actor`, `api_endpoint`, and `kind` belong to the issuer branch, which gives an omitted `kind` its effective value. A read model without a `question` fails."
    origin    = "source"
    cites     = source.spec
  }
}

dp "semantic_attributes" {
  controls       = [fr.stated_facts]
  responsibility = <<-EOT
    The closed list of semantic attributes: `description`, `aggregate`,
    `aggregate_dependencies`, `service`, `creates_aggregate`,
    `external_trigger`, `triggers`, and the required `question` of a read
    model, with `id_attribute` and `technical_attribute` on a field.
    `creates_aggregate = true` states that at least one successful outcome
    creates a stream. No rule infers it from a lifecycle or compares the two.
    The issuer branch owns the semantic attributes `actor`, `api_endpoint`, and
    `kind`.
  EOT
  decision       = "selected"
  why            = "The specification retains `aggregate_dependencies`, `technical_attribute`, `id_attribute`, and `external_trigger`, because their meaning cannot reliably be inferred."
  origin         = "source"
  cites          = [source.spec, source.rfc_0007]
}

fr "presentation_data" {
  parent    = dp.explicit_controls
  need      = need.stable_model_for_tools
  statement = "A tool can tell presentation data from meaning."
  origin    = "source"
  cites     = source.spec

  criterion "presentation_edit_isolated" {
    statement = "The specification names each attribute and block that is presentation data. An edit of a presentation attribute or of a `table` changes no edge, no scenario, no semantic field, and no judgment signal."
    origin    = "source"
    cites     = source.spec
  }
}

dp "presentation_blocks" {
  controls       = [fr.presentation_data]
  responsibility = "The presentation attributes `group_id`, `tags`, `sketched`, and `list_element`, and the `table` block with illustrative data beside a workflow. No rule reads them, and a `table` has no flow edge. The address control of the issuer branch owns `prototype` and `screen_image`."
  decision       = "selected"
  origin         = "source"
  cites          = source.spec
}

# ---------------------------------------------------------------------------
# Effects on the two requirements
# ---------------------------------------------------------------------------

influence {
  from             = [dp.semantic_attributes]
  to               = fr.stated_facts
  effect           = "material"
  mechanism        = "Each attribute states one fact, and no other rule sets its value."
  mechanism_source = "source"
  cites            = source.spec
}

influence {
  from             = [dp.presentation_blocks]
  to               = fr.presentation_data
  effect           = "material"
  mechanism        = "The list decides which attributes and blocks are presentation."
  mechanism_source = "source"
  cites            = source.spec
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.stated_facts
  effect           = "material"
  mechanism        = "`aggregate` and `aggregate_dependencies` are references. They use the exact lookup of the namespace."
  mechanism_source = "inferred"
  cites            = source.spec
}

influence {
  from    = [dp.qualified_namespace]
  to      = fr.presentation_data
  effect  = "none"
  because = "A `table` holds typed fields, and the namespace binds their types. That check belongs to typed integrity. A type change does not move presentation data into the semantic fields."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag, dp.workshop_record_blocks]
  to      = fr.stated_facts
  effect  = "none"
  because = "Each of these controls owns another concern and writes no semantic attribute. A layout edit moves whole blocks and keeps their content."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.pattern_grammar]
  to      = fr.stated_facts
  effect  = "none"
  because = "The pattern selects the elements, the edges, and the scenario shapes. The criterion leaves out the three screen attributes of the issuer branch, and the pattern gives no other attribute a value."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.case_list, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.stated_facts
  effect  = "none"
  because = "The requirement covers the attributes of catalog and workflow elements. The `description` or `aggregate` of a method fact belongs to that record and changes no element, and the validator does not infer `creates_aggregate` from a lifecycle."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.canonical_order]
  to      = fr.stated_facts
  effect  = "none"
  because = "Formatting never changes meaning."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.presentation_blocks]
  to      = fr.stated_facts
  effect  = "none"
  because = "Presentation data states no semantic fact."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles, dp.external_flag, dp.workshop_record_blocks]
  to      = fr.presentation_data
  effect  = "none"
  because = "Each of these controls owns another concern and writes no presentation data. A layout edit moves whole blocks and keeps their content."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.pattern_grammar]
  to      = fr.presentation_data
  effect  = "none"
  because = "A `table` can stand in each pattern. The issuer branch owns `prototype` and `screen_image`, and an edit of them stays apart from the semantic fields and changes no edge, scenario, or signal."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.case_list, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.presentation_data
  effect  = "none"
  because = "The method facts write no presentation data."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.canonical_order]
  to      = fr.presentation_data
  effect  = "none"
  because = "Formatting never changes meaning."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.semantic_attributes]
  to      = fr.presentation_data
  effect  = "none"
  because = "The two lists are separate. A semantic attribute states no presentation data."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

# ---------------------------------------------------------------------------
# Effects of the two controls on the other requirements
# ---------------------------------------------------------------------------

influence {
  from             = [dp.semantic_attributes]
  to               = fr.missing_issuer_report
  effect           = "material"
  mechanism        = "`EM404` accepts `external_trigger = true` as the reason of a command."
  mechanism_source = "inferred"
  cites            = [source.spec, source.rfc_0006]
}

influence {
  from             = [dp.semantic_attributes]
  to               = fr.pattern_behavior
  effect           = "material"
  mechanism        = "`EM404` reads `external_trigger`. Its report is a child requirement of the pattern behavior, so the effect also appears at this level. It changes no core validity."
  mechanism_source = "inferred"
  cites            = [source.spec, source.rfc_0006]
}

influence {
  from             = [dp.semantic_attributes]
  to               = fr.stream_identity
  effect           = "material"
  mechanism        = "`EM018` applies to each event that names the aggregate in its `aggregate` attribute."
  mechanism_source = "inferred"
  cites            = [source.spec, source.rfc_0007]
}

influence {
  from             = [dp.semantic_attributes]
  to               = fr.stream_lifecycle
  effect           = "material"
  mechanism        = "`EM017` compares the `aggregate` attribute of a transition event with the aggregate of the lifecycle."
  mechanism_source = "inferred"
  cites            = [source.spec, source.rfc_0007]
}

influence {
  from             = [dp.semantic_attributes, dp.presentation_blocks]
  to               = fr.determinism
  effect           = "material"
  mechanism        = "Each attribute needs a place in the formatter order, and each list in the IR needs an order."
  mechanism_source = "inferred"
  cites            = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.presentation_blocks]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "Neither a presentation attribute nor a `table` has a flow edge or a scenario effect."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.presentation_blocks]
  to      = fr.stream_identity
  effect  = "none"
  because = "`EM018` reads the fields of events. A `table` is not an event."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.presentation_blocks]
  to      = fr.stream_lifecycle
  effect  = "none"
  because = "No lifecycle rule reads presentation data."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.typed_integrity
  effect  = "none"
  because = "These attributes refer to declarations or hold values, and they change no declaration. A `table` declares typed fields, but the namespace owns the binding of their types and the check of their examples."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.board_story
  effect  = "none"
  because = "The board alone sets the story sequence. No attribute of an element enters it."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.chapter_grouping
  effect  = "none"
  because = "Chapters alone write membership."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.file_layout
  effect  = "none"
  because = "No attribute refers to a file or to a block position."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from             = [dp.semantic_attributes]
  to               = fr.team_policy
  effect           = "material"
  mechanism        = "`external_trigger` removes the signal `EM404` of a command. A content change can thus change the policy acceptance with the profile fixed."
  mechanism_source = "inferred"
  source           = "RFC 0004 section 6.4, judgment signals"
  cites            = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.presentation_blocks]
  to      = fr.team_policy
  effect  = "none"
  because = "No judgment rule reads presentation data."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.literal_titles
  effect  = "none"
  because = "A title has its own attribute. No other attribute gives a title."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.contract_origin
  effect  = "none"
  because = "The `external` flag of the context alone states the origin of a contract."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.workshop_records
  effect  = "none"
  because = "These attributes are not workshop records. They add no record."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.scenario_case
  effect  = "none"
  because = "A case is its own attribute, and no case rule reads these attributes."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.element_evidence
  effect  = "none"
  because = "An attach target is an element or a field, not an attribute of it."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.decision_records
  effect  = "none"
  because = "An attach target is an element or a field, not an attribute of it."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.open_record_kinds
  effect  = "none"
  because = "An attach target is an element or a field, not an attribute of it."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.field_sources
  effect  = "none"
  because = "`EM202` reads field references and canonical edges only."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.key_flags
  effect  = "none"
  because = "Each flag is its own attribute, and the validator infers no flag."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

# ---------------------------------------------------------------------------
# RFC 0008 (proposed): field facts and step examples
#
# The implementation accepts six attributes that the specification does not
# define. Other level 1 cells of dp.extended_fact_lists stay absent. RFC 0008
# section 7 lists the steps for an acceptance.
# ---------------------------------------------------------------------------

decision "stated_fact_lists" {
  addresses   = [fr.stated_facts]
  selected    = "v0_8_0_lists"
  provisional = true
  why         = "The released language defines the lists of `dp.semantic_attributes`. RFC 0008 proposes to add the six attributes that the implementation accepts, and its acceptance and release version stay open."
  cites       = [source.spec, source.rfc_0008]

  candidate "v0_8_0_lists" {
    dps = [dp.semantic_attributes]
    information { basis = "unknown" }
  }

  candidate "rfc_0008" {
    dps = [dp.extended_fact_lists, dp.field_fact_attributes, dp.step_example_list]
    information { basis = "unknown" }
  }

  candidate "removal" {
    dps = [dp.lists_without_undocumented]
    information { basis = "unknown" }
  }

  candidate "removal_of_mapping" {
    dps = [dp.lists_without_mapping]
    information { basis = "unknown" }
  }
}

dp "extended_fact_lists" {
  controls       = [fr.stated_facts]
  responsibility = "The lists of `dp.semantic_attributes`, plus the field facts `optional`, `generated`, `pii`, `mapping`, and `schema`, and the step attribute `examples`. No rule reads the six attributes after the check of their value kinds."
  decision       = "proposed"
  why            = "RFC 0008 is a proposal and is not part of the released language. The language owner selected the definition of all six attributes over their removal."
  origin         = "source"
  cites          = source.rfc_0008
}

fr "field_facts" {
  parent    = dp.extended_fact_lists
  need      = need.precise_behavior
  statement = "An author can state whether a field value can be absent, who fills it, whether it is personal data, and which metadata an import kept for it."
  origin    = "source"
  cites     = source.rfc_0008

  criterion "effective_field_fact" {
    statement = "An author can state each value, also `false` and an empty string. The effective value of a field is its own stated value, then the value of its `field_type`. No diagnostic other than `EM007` depends on a field fact."
    origin    = "source"
    cites     = source.rfc_0008
  }
}

dp "field_fact_attributes" {
  controls       = [fr.field_facts]
  responsibility = "The optional attributes `optional`, `generated`, and `pii` (Boolean) and `mapping` and `schema` (string) on `field`, `subfield`, and `field_type`, with the rule for the effective value. `mapping` and `schema` keep the text of an imported JSON model. The validator resolves neither, and `field_source` alone states a source."
  decision       = "proposed"
  origin         = "source"
  cites          = source.rfc_0008
}

fr "step_values" {
  parent    = dp.extended_fact_lists
  need      = need.precise_behavior
  statement = "An author can state the concrete values of each occurrence in a scenario step."
  origin    = "source"
  cites     = source.rfc_0008

  criterion "values_kept_as_written" {
    statement = "An author can state one object of `examples` for each occurrence. The attribute changes no step count, and no rule compares its keys or values with fields."
    origin    = "source"
    cites     = source.rfc_0008
  }
}

dp "step_example_list" {
  controls       = [fr.step_values]
  responsibility = "The optional step attribute `examples`, a list of objects with constant values."
  decision       = "proposed"
  origin         = "source"
  cites          = source.rfc_0008
}

dp "lists_without_undocumented" {
  controls       = [fr.stated_facts]
  responsibility = "The lists of `dp.semantic_attributes`, and an implementation that rejects the six attributes with `EM000`."
  decision       = "rejected"
  why            = "More than 250 lines of the example models use the attributes, and the method plugin needs `generated` and `pii`."
  origin         = "source"
  cites          = source.rfc_0008
}

dp "lists_without_mapping" {
  controls       = [fr.stated_facts]
  responsibility = "The lists of `dp.extended_fact_lists` without `mapping`."
  decision       = "rejected"
  why            = "The language owner selected the definition of all six attributes. RFC 0007 rejected `mapping` strings as field sources only, and RFC 0008 keeps them as import metadata."
  origin         = "source"
  cites          = [source.rfc_0008, source.rfc_0007]
}

influence {
  from             = [dp.extended_fact_lists]
  to               = fr.stated_facts
  effect           = "material"
  mechanism        = "Each attribute states one fact, and no other rule sets its value."
  mechanism_source = "source"
  cites            = source.rfc_0008
}

influence {
  from             = [dp.field_fact_attributes]
  to               = fr.field_facts
  effect           = "material"
  mechanism        = "The attributes hold the facts, and the rule for the effective value resolves a field against its `field_type`."
  mechanism_source = "source"
  cites            = source.rfc_0008
}

influence {
  from             = [dp.step_example_list]
  to               = fr.step_values
  effect           = "material"
  mechanism        = "The list holds one object for each occurrence."
  mechanism_source = "source"
  cites            = source.rfc_0008
}

influence {
  from    = [dp.step_example_list]
  to      = fr.field_facts
  effect  = "none"
  because = "A step example states values, not facts about a field."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0008
}

influence {
  from    = [dp.field_fact_attributes]
  to      = fr.step_values
  effect  = "none"
  because = "No rule compares `examples` with the fields of the step target."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0008
}
