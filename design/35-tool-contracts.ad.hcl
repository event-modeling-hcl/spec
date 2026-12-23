# Level 1 contracts with authors and tools: the diagnostics and the shape of
# the typed IR.
#
# The v0.4.0 analysis states both contracts (FR6.1 and FR7.2), but RFC 0004
# and RFC 0007 give them no row. Each contract comes late in the design order,
# because it reports or holds the facts of the other controls. The cells are
# inferences from the specification and from the pattern of RFC 0007 section
# 6.4 for the formatter and the IR order.

# ---------------------------------------------------------------------------
# Requirements and controls
# ---------------------------------------------------------------------------

fr "problem_reports" {
  alias     = "Analysis v0.4.0 FR6.1"
  parent    = dp.explicit_controls
  need      = need.early_mistakes
  statement = "Each objective violation stops the core model and names its place and a stable code."
  origin    = "source"
  cites     = [source.analysis_v040, source.spec]

  criterion "violation_located" {
    statement = "Each objective violation gives an error in every profile, with a stable `EMxxx` code and with the file, the line, and the column of its source. A retired code never gets another meaning."
    origin    = "source"
    cites     = [source.rfc_0004, source.spec]
  }

  criterion "unknown_syntax_fails" {
    statement = "A block, an attribute, or a value that the language does not define fails. A missing required attribute fails."
    origin    = "source"
    cites     = source.spec
  }
}

dp "diagnostic_registry" {
  alias          = "Analysis v0.4.0 DP6.1"
  controls       = [fr.problem_reports]
  responsibility = <<-EOT
    The code registry and the report form. The families are `EM0xx`
    structure, `EM1xx` references, `EM2xx` flow, `EM3xx` scenarios, and `EM4xx`
    judgment. The codes from `EM000` to `EM305` are core errors in every
    profile. `EM006`, `EM011`, `EM012`, `EM013`, and `EM407` are retired. A
    diagnostic prints `file:line:column: Severity EMxxx: Summary: Detail`. The
    registry gives one code to each kind of schema violation: `EM000` for an
    unsupported block or attribute and for a missing required attribute,
    `EM007` for a value of the wrong kind or an empty required text, and
    `EM008` for an unknown enum value. The control that defines a block owns
    its attributes, the required ones, and their legal values. The control of
    each rule owns the condition of its code. The severity map owns the
    severity of each judgment code.
  EOT
  decision       = "selected"
  origin         = "source"
  cites          = [source.analysis_v040, source.rfc_0004, source.spec]
}

fr "tool_model" {
  alias      = "Analysis v0.4.0 FR7.2"
  parent     = dp.explicit_controls
  need       = need.stable_model_for_tools
  statement  = "A tool reads the whole model from one normalized shape and does not read raw text."
  bounded_by = [constraint.v081_core_validity]
  origin     = "source"
  cites      = [source.analysis_v040, source.spec]

  criterion "one_normalized_shape" {
    statement = "The IR holds each accepted fact of the source. One edge list runs every edge from its source to its target. An omitted title is absent. A stated default has its effective value, and the JSON keys match the specification."
    origin    = "source"
    cites     = source.spec
  }

  # RFC 0007 section 6.2 puts the count of the cases under FRA1. The language
  # owner decided that this requirement alone says what the IR holds.
  # Otherwise, a change of the IR shape breaks the requirement of each fact.
  criterion "facts_readable_from_ir" {
    statement = "The IR holds each semantic attribute as stated, and it holds presentation data apart from the semantic fields. It holds the case of each scenario, so that a tool counts the cases from the IR alone. It holds the effective kind and the effective status of each hotspot, and both key flags of each field. It holds the error kind of each error step that states one."
    origin    = "source"
    cites     = [source.spec, source.rfc_0007, source.rfc_0011]
  }
}

dp "ir_shape" {
  alias          = "Analysis v0.4.0 DP7.2"
  controls       = [fr.tool_model]
  responsibility = <<-EOT
    The shape of the typed IR: the board sequence and the off-board set, the
    workflows with their elements and scenarios, the semantic fields and the
    presentation fields, the top-level records, and one `Edges` list. An edge
    from a catalog event carries the `external` value of its context. The IR
    has no field for the form of a scenario. A field reference is an object
    with `reference`, `element`, and `path`. The keys `screen_kind`,
    `hotspot_kind`, `source_kind`, and `decision_kind` stay apart from `kind`,
    the block kind. The sort keys own the order, and the read-only policy owns
    the construction gate.
  EOT
  decision       = "selected"
  origin         = "source"
  cites          = [source.analysis_v040, source.rfc_0004, source.rfc_0007, source.spec]
}

# ---------------------------------------------------------------------------
# Effects on the two requirements
# ---------------------------------------------------------------------------

influence {
  from             = [dp.diagnostic_registry]
  to               = fr.problem_reports
  effect           = "material"
  mechanism        = "The registry gives each violation a stable code and a place, also each unknown block, attribute, and value."
  mechanism_source = "source"
  cites            = source.spec
}

influence {
  from             = [dp.qualified_namespace, dp.board_list, dp.chapter_membership, dp.file_union, dp.optional_titles, dp.pattern_grammar, dp.external_flag, dp.workshop_record_blocks, dp.case_list, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags, dp.semantic_attributes, dp.presentation_blocks]
  to               = fr.problem_reports
  effect           = "material"
  mechanism        = "Each control defines blocks, attributes, or rules. Together, their lists are the closed schema of the language, so a new list entry changes what is unknown syntax. Each new rule needs a code."
  mechanism_source = "inferred"
  cites            = [source.spec, source.rfc_0004, source.rfc_0007]
}

influence {
  from    = [dp.profile_policy]
  to      = fr.problem_reports
  effect  = "none"
  because = "The core codes are errors in every profile. The profile reads judgment codes only."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.canonical_order, dp.ir_shape]
  to      = fr.problem_reports
  effect  = "none"
  because = "Formatting and the IR add no rule and reject no source."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from             = [dp.ir_shape]
  to               = fr.tool_model
  effect           = "material"
  mechanism        = "The shape gives each accepted fact one place and one key."
  mechanism_source = "source"
  cites            = source.spec
}

influence {
  from             = [dp.qualified_namespace, dp.board_list, dp.chapter_membership, dp.optional_titles, dp.pattern_grammar, dp.external_flag, dp.workshop_record_blocks, dp.case_list, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags, dp.semantic_attributes, dp.presentation_blocks]
  to               = fr.tool_model
  effect           = "material"
  mechanism        = "Each control adds facts to the model. Each fact needs a field in the IR."
  mechanism_source = "inferred"
  source           = "RFC 0007 section 4.3 for the v0.8.0 controls"
  cites            = [source.spec, source.rfc_0004, source.rfc_0007]
}

influence {
  from    = [dp.file_union]
  to      = fr.tool_model
  effect  = "none"
  because = "The IR does not depend on file names or block placement."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.profile_policy]
  to      = fr.tool_model
  effect  = "none"
  because = "A profile edit leaves core validity and the IR identical."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.canonical_order]
  to      = fr.tool_model
  effect  = "none"
  because = "The formatter changes no IR. A sort key orders the entries of a list and does not decide its fields."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry]
  to      = fr.tool_model
  effect  = "none"
  because = "A diagnostic is not a part of the IR."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

# ---------------------------------------------------------------------------
# Effects of the two controls on the other requirements
# ---------------------------------------------------------------------------

influence {
  from             = [dp.ir_shape]
  to               = fr.determinism
  effect           = "material"
  mechanism        = "Each list of the IR needs a sort key."
  mechanism_source = "inferred"
  cites            = [source.spec, source.rfc_0004, source.rfc_0007]
}

influence {
  from    = [dp.diagnostic_registry]
  to      = fr.determinism
  effect  = "none"
  because = "A diagnostic is not a part of the formatted text or of the IR."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.typed_integrity
  effect  = "none"
  because = "Diagnostics and the IR are outputs. No lookup and no type binding reads them."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.board_story
  effect  = "none"
  because = "Diagnostics and the IR are outputs. The board alone sets the story sequence."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.chapter_grouping
  effect  = "none"
  because = "Diagnostics and the IR are outputs. Chapters alone write membership."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.file_layout
  effect  = "none"
  because = "Diagnostics and the IR are outputs. The placement of blocks has no meaning for either of them, apart from the source location."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.team_policy
  effect  = "none"
  because = "Diagnostics and the IR are outputs. The severity map alone gives a severity to a judgment code."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.literal_titles
  effect  = "none"
  because = "The title control alone owns the rule against derived titles. A report shows a title and writes none, and the IR shape holds the literal title."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "The pattern rules own the condition of each pattern code. The registry fixes the core class of these codes for each profile, and no edit of a model changes it."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.contract_origin
  effect  = "none"
  because = "Diagnostics and the IR are outputs. The `external` flag alone states the origin."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.workshop_records
  effect  = "none"
  because = "Diagnostics and the IR are outputs. No record comes from an output."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.scenario_case
  effect  = "none"
  because = "The case control owns the two closed groups. The registry gives the code `EM008` to an unknown value. The tool model alone requires the case in the IR."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.stream_identity
  effect  = "none"
  because = "Diagnostics and the IR are outputs. `EM018` keeps its condition in the identity control."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.stream_lifecycle
  effect  = "none"
  because = "Diagnostics and the IR are outputs. `EM017` keeps its conditions in the lifecycle control."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.element_evidence
  effect  = "none"
  because = "The evidence control owns the required attributes of its records. The registry gives the code of a violation, and the IR holds the result."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.decision_records
  effect  = "none"
  because = "The decision control owns its required attributes and the closed list of its `signal` values. The registry gives the code of a violation, and a decision never changes a diagnostic."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.open_record_kinds
  effect  = "none"
  because = "The hotspot control owns the kinds and the default kind, and the effective status alone controls `EM406`. The tool model alone requires the effective kind and the effective status in the IR."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.field_sources
  effect  = "none"
  because = "Diagnostics and the IR are outputs. `EM202` keeps its conditions in the field source control."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.key_flags
  effect  = "none"
  because = "The flag control owns the two attributes, and no rule reads them. The tool model alone requires both flags in the IR."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.stated_facts
  effect  = "none"
  because = "The attribute control owns the closed list and the required `question`. The registry gives the code of a violation. The tool model alone requires the stated value in the IR."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.presentation_data
  effect  = "none"
  because = "The presentation control owns the list. The registry gives the code of a violation. The tool model alone requires that the IR keeps this data apart."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}
