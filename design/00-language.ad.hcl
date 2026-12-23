# Axiomatic Design model of the Event Modeling HCL language, v0.10.0.
#
# This file holds the design root, the sources, the needs, the constraints,
# the operating range, the root requirement, and the level 1 branch of
# RFC 0004 (FR1 to FR10). Other files of this folder hold the other branches.
#
# Influence claims use the operating range `context.accepted_edits` for every
# zero. Run `adhcl validate --context context.accepted_edits design` to apply
# them.
#
# Change this model before ../eventmodeling.hclspec.md. `make check` validates
# it and rejects a specification change that comes first (CONTRIBUTING.md).

# ---------------------------------------------------------------------------
# Sources
# ---------------------------------------------------------------------------

source "spec" {
  title = "Event Modeling HCL Specification v0.10.0"
  url   = "../eventmodeling.hclspec.md"
}

source "changelog" {
  title = "Event Modeling HCL changelog"
  url   = "../CHANGELOG.md"
}

source "analysis_v040" {
  title = "Axiomatic Design Analysis of Event Modeling HCL v0.4.0"
  url   = "../axiomatic-design-analysis.md"
}

source "adr_0002" {
  title = "ADR 0002: Native Event Modeling HCL Language"
  url   = "../adrs/0002-hcl-native-surface.md"
}

source "rfc_0001" {
  title = "RFC 0001: Field Shorthand and Screen Fields (accepted for v0.3.0)"
  url   = "../rfcs/0001-field-shorthand-and-screen-fields.md"
}

source "rfc_0002" {
  title = "RFC 0002: Multi-file Models (accepted for v0.4.0)"
  url   = "../rfcs/0002-multi-file-models.md"
}

source "rfc_0003" {
  title = "RFC 0003: Hotspot Resolution (proposed)"
  url   = "../rfcs/0003-hotspot-resolution.md"
}

source "rfc_0004" {
  title = "RFC 0004: Uncoupled Authoring Controls (accepted for v0.5.0)"
  url   = "../rfcs/0004-uncoupled-authoring-controls.md"
}

source "rfc_0005" {
  title = "RFC 0005: View Scenarios in Automations (accepted for v0.6.0)"
  url   = "../rfcs/0005-automation-view-scenarios.md"
}

source "rfc_0006" {
  title = "RFC 0006: API Screens (accepted for v0.7.0)"
  url   = "../rfcs/0006-api-screens.md"
}

source "rfc_0007" {
  title = "RFC 0007: Method Facts in the Model (accepted for v0.8.0)"
  url   = "../rfcs/0007-method-facts.md"
}

source "rfc_0008" {
  title = "RFC 0008: Field Facts and Step Examples (proposed)"
  url   = "../rfcs/0008-field-facts-and-step-examples.md"
}

source "rfc_0009" {
  title = "RFC 0009: Shelf Signal Minimum (accepted for v0.8.1)"
  url   = "../rfcs/0009-shelf-signal-minimum.md"
}

source "rfc_0010" {
  title = "RFC 0010: Parts (accepted for v0.10.0)"
  url   = "../rfcs/0010-parts.md"
}

source "rfc_0011" {
  title = "RFC 0011: Error Kinds (accepted for v0.9.0)"
  url   = "../rfcs/0011-error-kinds.md"
}

source "issue_1" {
  title = "GitHub issue 1: a stable kind for the error of a scenario, next to the reason text"
  url   = "https://github.com/event-modeling-hcl/spec/issues/1"
}

# ---------------------------------------------------------------------------
# Design root and operating range
# ---------------------------------------------------------------------------

design "event_modeling_hcl" {
  boundary = <<-EOT
    The Event Modeling HCL language v0.10.0. The design includes the source
    files, the discovery of member files, validation, diagnostics and
    profiles, formatting, and the typed IR. The typed IR is the normalized
    model that tools read. The validator is the part of the tool that finds
    rule violations. The design excludes deployment, event execution,
    scenario runners, JSON conversion, migration of v0.4.0 models, and tool
    reports such as `emhcl status` and `emhcl coverage`. It also excludes the
    comparison reports of RFC 0007 section 4.5, which have their own design
    boundary.
  EOT
  level    = "Language architecture: language rules and the responsibilities of the validator, the typed IR, and the formatter. No code, packages, or classes."
  workload = workload.model_sources
  cites    = [source.spec, source.rfc_0004, source.rfc_0007]
}

workload "model_sources" {
  description = "Single `.em.hcl` files and folders with any finite number of direct member files that the implementation can process. The specification states no latency bound and no bound on model size."
  origin      = "source"
  cites       = source.rfc_0004
}

assumption "consistent_snapshot" {
  statement = "The source tree is a consistent snapshot during each load. No other process edits member files while the tool reads them."
  status    = "assumed"
  origin    = "source"
  cites     = source.rfc_0004
}

context "accepted_edits" {
  description = <<-EOT
    Accepted edits of structurally valid models. Board edits permute existing
    entries. Chapter edits and part edits keep existing valid references and
    exclusive membership. Layout edits move whole blocks and do not change member
    discovery. Renames of identities are in the range, together with the
    repair of their references. Malformed syntax and broken references stay
    errors and are outside the range.
  EOT
  assumes  = [assumption.consistent_snapshot]
  workload = workload.model_sources
  origin   = "source"
  cites    = [source.rfc_0004, source.rfc_0007, source.rfc_0010]
}

# ---------------------------------------------------------------------------
# Stakeholders and needs
# ---------------------------------------------------------------------------

stakeholder "domain_experts" {
  role  = "Domain experts who, with developers, write an event model as plain text and review it in version control."
  cites = [source.rfc_0004, source.analysis_v040]
}

stakeholder "model_authors" {
  role  = "Model authors who write and change `.em.hcl` files."
  cites = source.rfc_0004
}

stakeholder "tool_authors" {
  role  = "Tool authors who read the typed IR, for example diagrams, export, and code generators."
  cites = [source.rfc_0004, source.analysis_v040]
}

stakeholder "review_teams" {
  role  = "Teams that review models in version control and decide how strictly the tool treats modeling judgment."
  cites = [source.rfc_0004, source.analysis_v040]
}

stakeholder "method_skill_authors" {
  role  = "Authors of method skills. A method skill is an agent instruction that does one step of the Event Modeling method."
  cites = source.rfc_0007
}

need "plain_text_models" {
  statement   = "Domain experts and developers write an event model as plain text that they can review in version control."
  stakeholder = stakeholder.domain_experts
  origin      = "source"
  cites       = source.analysis_v040
}

need "early_mistakes" {
  statement   = "Authors find modeling mistakes before the model reaches other people or tools."
  stakeholder = stakeholder.model_authors
  origin      = "source"
  cites       = source.analysis_v040
}

need "stable_model_for_tools" {
  statement   = "Downstream tools read one stable model and not raw text."
  stakeholder = stakeholder.tool_authors
  origin      = "source"
  cites       = source.analysis_v040
}

need "catalog_growth" {
  statement   = "Grow the catalog without unrelated field repairs."
  stakeholder = stakeholder.model_authors
  origin      = "source"
  cites       = source.rfc_0004
}

need "board_story" {
  statement   = "Change the board story without changes to groups or storage."
  stakeholder = stakeholder.model_authors
  origin      = "source"
  cites       = source.rfc_0004
}

need "story_groups" {
  statement   = "Change story groups without a move of the board."
  stakeholder = stakeholder.model_authors
  origin      = "source"
  cites       = source.rfc_0004
}

need "file_layout" {
  statement   = "Split and rename files without model changes."
  stakeholder = stakeholder.model_authors
  origin      = "source"
  cites       = source.rfc_0004
}

need "team_policy" {
  statement   = "Apply team policy without the loss of a valid model."
  stakeholder = stakeholder.review_teams
  origin      = "source"
  cites       = source.rfc_0004
}

need "readable_names" {
  statement   = "Change readable names without identity repair."
  stakeholder = stakeholder.domain_experts
  origin      = "source"
  cites       = source.rfc_0004
}

need "precise_behavior" {
  statement   = "Keep behavior precise."
  stakeholder = stakeholder.domain_experts
  origin      = "source"
  cites       = source.rfc_0004
}

need "deterministic_output" {
  statement   = "Keep text and tool output deterministic."
  stakeholder = stakeholder.tool_authors
  origin      = "source"
  cites       = source.rfc_0004
}

need "contract_origin" {
  statement   = "See which contracts come from outside the system."
  stakeholder = stakeholder.domain_experts
  origin      = "source"
  cites       = source.rfc_0004
}

need "workshop_records" {
  statement   = "Keep workshop records without a change to behavior."
  stakeholder = stakeholder.domain_experts
  origin      = "source"
  cites       = source.rfc_0004
}

# ---------------------------------------------------------------------------
# Constraints
# ---------------------------------------------------------------------------

constraint "hcl_syntax" {
  statement = "The source syntax is HCL."
  kind      = "technology"
  origin    = "source"
  cites     = [source.adr_0002, source.rfc_0007]
}

constraint "upstream_domain_reference" {
  statement = "The upstream Event Modeling Specification is the domain reference."
  kind      = "compatibility"
  origin    = "source"
  cites     = source.spec
}

constraint "source_only_authority" {
  statement = "The source text is the only authority. The language has no `include`, no `import`, no modules, no variables, no computed values, and no formula language."
  kind      = "language"
  origin    = "source"
  cites     = [source.spec, source.rfc_0007]
}

constraint "block_kinds_snake_case" {
  statement = "Event Modeling concepts are block kinds. Labels are lower snake case."
  kind      = "language"
  origin    = "source"
  cites     = [source.spec, source.rfc_0007]
}

constraint "additive_v080" {
  statement = "The v0.8.0 revision is additive. Every valid v0.7.0 model stays valid, keeps its meaning, and keeps its set of diagnostic codes and severities."
  kind      = "compatibility"
  origin    = "source"
  cites     = [source.spec, source.rfc_0007]
}

constraint "v081_core_validity" {
  statement = "The v0.8.1 revision changes no core validity. Every valid v0.8.0 model stays valid. Only the `EM405` minimum and the effective hotspot `status` in the IR change."
  kind      = "compatibility"
  origin    = "source"
  cites     = [source.spec, source.rfc_0009]
}

constraint "additive_v090" {
  statement = "The v0.9.0 revision is additive. Every valid v0.8.1 model stays valid, keeps its meaning, and keeps its set of diagnostic codes and severities."
  kind      = "compatibility"
  origin    = "source"
  cites     = [source.spec, source.rfc_0011]
}

constraint "additive_v0100" {
  statement = "The v0.10.0 revision is additive. Every valid v0.9.0 model stays valid, keeps its meaning, and keeps its set of diagnostic codes and severities."
  kind      = "compatibility"
  origin    = "source"
  cites     = [source.spec, source.rfc_0010]
}

constraint "v070_controls_stay" {
  statement = "The v0.7.0 controls stay. The board alone sets the story order. Chapters own membership only. File layout has no meaning. The profile assigns severity only. Core validity alone gates the IR. Titles are literal. Scenario rules read the workflow keyword and the step target kinds, not the edges."
  kind      = "compatibility"
  origin    = "source"
  cites     = source.rfc_0007
}

constraint "exact_lookup" {
  statement = "Reference resolution stays an exact lookup. No reference form searches for a name."
  kind      = "language"
  origin    = "source"
  cites     = [source.spec, source.rfc_0007]
}

constraint "no_new_judgment_signal" {
  statement = "RFC 0007 adds no judgment signal. The profile table does not change."
  kind      = "scope"
  origin    = "source"
  cites     = [source.spec, source.rfc_0007]
}

constraint "view_form_additive" {
  statement = "The v0.6.0 revision is additive. Every v0.5.0 model stays valid and keeps its meaning."
  kind      = "compatibility"
  origin    = "source"
  cites     = [source.spec, source.rfc_0005]
}

constraint "no_new_keyword" {
  statement = "RFC 0005 and RFC 0006 add no new block kind and no new keyword."
  kind      = "language"
  origin    = "source"
  cites     = [source.rfc_0005, source.rfc_0006]
}

constraint "read_model_in_automation" {
  statement = "The read model of an automation view form scenario stays inside its automation."
  kind      = "language"
  origin    = "source"
  cites     = source.rfc_0005
}

constraint "v070_core_validity" {
  statement = "Every v0.6.0 model keeps its core validity under v0.7.0."
  kind      = "compatibility"
  origin    = "source"
  cites     = [source.spec, source.rfc_0006]
}

constraint "json_schema_unchanged" {
  statement = "The Eventmodelers JSON schema does not change."
  kind      = "compatibility"
  origin    = "source"
  cites     = source.rfc_0006
}

# ---------------------------------------------------------------------------
# Level 0
# ---------------------------------------------------------------------------

fr "validated_text_models" {
  alias      = "FR0"
  need       = [need.plain_text_models, need.early_mistakes, need.stable_model_for_tools]
  statement  = "Let people write an event model as validated text that tools can use."
  bounded_by = [constraint.hcl_syntax, constraint.upstream_domain_reference, constraint.source_only_authority, constraint.block_kinds_snake_case]
  origin     = "source"
  cites      = [source.analysis_v040, source.rfc_0004]

  criterion "separate_concerns" {
    statement = "Authors change separate model concerns without unrelated repair work, and invalid behavior still fails."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "explicit_controls" {
  alias          = "DP0"
  controls       = [fr.validated_text_models]
  responsibility = "A native HCL language with three companions. The validator finds problems. The typed IR gives tools a normalized model. The formatter gives one layout. Each authoring concern has one explicit control, and no control supplies a default for another concern."
  decision       = "selected"
  why            = "RFC 0004 replaced the v0.4.0 rules that connected field binding, board order, chapters, file layout, policy, titles, and contract origin. v0.5.0 adopted it, and v0.6.0 to v0.10.0 keep it."
  origin         = "source"
  cites          = [source.analysis_v040, source.rfc_0004, source.spec]
}

influence {
  from             = [dp.explicit_controls]
  to               = fr.validated_text_models
  effect           = "material"
  mechanism        = "The validator rejects invalid models, the typed IR gives tools one normalized model, and the formatter gives one layout. One explicit control for each concern keeps an edit inside its own concern."
  mechanism_source = "source"
  cites            = [source.analysis_v040, source.rfc_0004]
}

# ---------------------------------------------------------------------------
# Level 1, RFC 0004 branch: FR1 to FR10
# ---------------------------------------------------------------------------

fr "typed_integrity" {
  alias     = "RFC 0004 FR1"
  parent    = dp.explicit_controls
  need      = [need.catalog_growth, need.precise_behavior]
  statement = "Typed integrity: references, field types, and examples agree with their declarations."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "exact_resolution" {
    statement = "Each reference resolves to exactly one element of the expected kind."
    origin    = "source"
    cites     = source.rfc_0004
  }

  criterion "explicit_types" {
    statement = "Each field and subfield states its type."
    origin    = "source"
    cites     = source.rfc_0004
  }

  criterion "conforming_examples" {
    statement = "Each example conforms to its bound type and cardinality."
    origin    = "source"
    cites     = source.rfc_0004
  }

  criterion "stable_bindings" {
    statement = "The addition of an unreferenced declaration, also with a repeated short name, leaves every existing resolution identical."
    origin    = "source"
    cites     = source.rfc_0004
  }

  criterion "fields_list_binds_types" {
    statement = "Each entry of a `fields` list declares one field. The last segment of the traversal gives its name, and the traversal gives its type. A name that repeats across the list and the `field` blocks fails."
    origin    = "source"
    cites     = [source.rfc_0001, source.spec]
  }
}

dp "qualified_namespace" {
  alias          = "RFC 0004 DP1"
  controls       = [fr.typed_integrity]
  responsibility = <<-EOT
    A closed, qualified namespace. A bounded context owns its events,
    aggregates, and field types. A label is lower snake case (`EM003`). IDs are
    unique in their spaces (`EM002`). Traversals resolve by exact lookup. A
    wrong-form or wrong-kind reference is `EM101`, and an unresolved reference
    is `EM102`. Every field has an explicit type: a built-in type string or
    a `field_type` traversal. The built-in types are `String`, `Boolean`,
    `Double`, `Decimal`, `Long`, `Custom`, `Date`, `DateTime`, `UUID`, and
    `Int`. A missing or invalid type is `EM009`. `cardinality` is `Single` or `List`. The validator compares
    literals with the bound type, and a literal that does not match its type or
    cardinality is `EM010`. Events, workflow elements, tables, and scenario
    steps hold fields with the same rules. A `fields` list is a shorthand for
    typed fields without other attributes. There is no search, no inference,
    and no default.
  EOT
  decision       = "selected"
  owns_state     = [state.bindings]
  bounded_by     = [constraint.exact_lookup]
  origin         = "source"
  cites          = [source.rfc_0001, source.rfc_0004, source.spec]
}

fr "board_story" {
  alias     = "RFC 0004 FR2"
  parent    = dp.explicit_controls
  need      = need.board_story
  statement = "Board story: the board alone sets the story sequence."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "sequence_equals_list" {
    statement = "The story sequence equals `board.workflows` exactly."
    origin    = "source"
    cites     = source.rfc_0004
  }

  criterion "board_edit_isolated" {
    statement = "A board edit changes no binding, membership, layout, flow, scenario, or title."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "board_list" {
  alias          = "RFC 0004 DP2"
  controls       = [fr.board_story]
  responsibility = "One `board.workflows` list. It selects the story workflows and orders them. A workflow that the list omits is off-board. It stays valid and gets no diagnostic. A missing or repeated `board` block is `EM015`. A repeated entry is `EM016`."
  decision       = "selected"
  owns_state     = [state.story_sequence]
  origin         = "source"
  cites          = [source.rfc_0004, source.spec]
}

fr "chapter_grouping" {
  alias     = "RFC 0004 FR3"
  parent    = dp.explicit_controls
  need      = need.story_groups
  statement = "Grouping: chapters group workflows without an effect on story order."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "membership_edit_isolated" {
    statement = "A chapter membership edit leaves the story sequence unchanged."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "chapter_membership" {
  alias          = "RFC 0004 DP3"
  controls       = [fr.chapter_grouping]
  responsibility = "Chapters own membership sets, not order. A workflow is in at most one chapter (`EM014`). A repeated entry is `EM002`. A chapter that lists no workflow is `EM005`."
  decision       = "selected"
  owns_state     = [state.group_membership]
  origin         = "source"
  cites          = [source.rfc_0004, source.spec]
}

fr "file_layout" {
  alias     = "RFC 0004 FR4"
  parent    = dp.explicit_controls
  need      = need.file_layout
  statement = "Layout: the placement of blocks in files has no model meaning."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "layout_preserves_model" {
    statement = "A move of whole blocks among member files preserves the normalized model and the set of diagnostic codes and severities. Source locations can change."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "file_union" {
  alias          = "RFC 0004 DP4"
  controls       = [fr.file_layout]
  responsibility = "The model is the union of the top-level blocks of its direct `.em.hcl` member files. Top-level blocks have no source-order meaning between them. File names select discovery and diagnostic locations, not order. A folder with no member file is `EM001`. The same top-level ID in two files is `EM002`."
  decision       = "selected"
  owns_state     = [state.source_snapshot]
  holds_if       = [assumption.consistent_snapshot]
  origin         = "source"
  cites          = [source.rfc_0002, source.rfc_0004, source.spec]
}

fr "team_policy" {
  alias     = "RFC 0004 FR5"
  parent    = dp.explicit_controls
  need      = need.team_policy
  statement = "Policy: a team chooses the strictness of judgment without an effect on core validity."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "profile_edit_isolated" {
    statement = "A profile edit changes judgment severity and policy status only. Core validity and the IR stay identical."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "profile_policy" {
  alias          = "RFC 0004 DP5"
  controls       = [fr.team_policy]
  responsibility = "A profile severity map that applies to judgment signals after core validation. The profiles are `workshop`, `valid`, and `strict`."
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0004, source.spec]
}

fr "literal_titles" {
  alias     = "RFC 0004 FR6"
  parent    = dp.explicit_controls
  need      = need.readable_names
  statement = "Titles: readable names change without an effect on identity."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "title_edit_isolated" {
    statement = "A title edit changes display text only."
    origin    = "source"
    cites     = source.rfc_0004
  }

  criterion "no_derived_title" {
    statement = "An identity rename does not derive a new title."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "optional_titles" {
  alias          = "RFC 0004 DP6"
  controls       = [fr.literal_titles]
  responsibility = "Optional literal titles. The IR holds no derived title. An omitted title is absent."
  decision       = "selected"
  owns_state     = [state.title_text]
  origin         = "source"
  cites          = [source.rfc_0004, source.spec]
}

fr "pattern_behavior" {
  alias     = "RFC 0004 FR7"
  parent    = dp.explicit_controls
  need      = need.precise_behavior
  statement = "Pattern behavior: each workflow is a valid instance of its pattern."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "valid_pattern_instance" {
    statement = "Each workflow has the allowed elements, the canonical edges, and the scenario shapes of its pattern."
    origin    = "source"
    cites     = source.rfc_0004
  }

  criterion "invalid_behavior_fails" {
    statement = "Invalid flows and invalid scenarios prevent a core model."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "pattern_grammar" {
  alias          = "RFC 0004 DP7"
  controls       = [fr.pattern_behavior]
  responsibility = "A pattern grammar that the workflow keyword selects: `state_change`, `state_view`, or `automation`."
  decision       = "selected"
  why            = "RFC 0006 analyzed the issuer branch of a command alone. This model puts that branch under the pattern grammar, because the pattern rules own the `EM401` to `EM405` signals (RFC 0004 section 4.4)."
  origin         = "source"
  cites          = [source.rfc_0004, source.rfc_0006, source.spec]
}

fr "contract_origin" {
  alias     = "RFC 0004 FR8"
  parent    = dp.explicit_controls
  need      = need.contract_origin
  statement = "Contract origin: the model states once whether a contract comes from outside the system."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "single_origin_statement" {
    statement = "The owning context states the origin of each contract once. No workflow keyword or workflow rule restates it."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "external_flag" {
  alias          = "RFC 0004 DP8"
  controls       = [fr.contract_origin]
  responsibility = "The context `external` flag is the only origin statement. The IR copies it as a boundary mark onto each edge whose source is a catalog event. A translation is an automation with an external edge."
  decision       = "selected"
  owns_state     = [state.contract_origins]
  origin         = "source"
  cites          = [source.rfc_0004, source.spec]
}

fr "determinism" {
  alias     = "RFC 0004 FR9"
  parent    = dp.explicit_controls
  need      = need.deterministic_output
  statement = "Determinism: text and tool output have one order."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "idempotent_format" {
    statement = "Two formatting passes give the same text."
    origin    = "source"
    cites     = source.rfc_0004
  }

  criterion "format_keeps_ir" {
    statement = "Formatting changes no IR."
    origin    = "source"
    cites     = source.rfc_0004
  }

  criterion "layout_independent_ir" {
    statement = "Equivalent file layouts give identical ordered IR."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "canonical_order" {
  alias          = "RFC 0004 DP9"
  controls       = [fr.determinism]
  responsibility = "Canonical order rules: a per-file formatter and fixed IR sort keys."
  decision       = "selected"
  origin         = "source"
  cites          = source.rfc_0004
}

fr "workshop_records" {
  alias     = "RFC 0004 FR10"
  parent    = dp.explicit_controls
  need      = need.workshop_records
  statement = "Workshop records: the model keeps workshop information without an effect on behavior."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "no_behavior_effect" {
    statement = "Actors, teams, systems, owners, hotspots, and workflow status add no edges, scenarios, order, or membership."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "workshop_record_blocks" {
  alias          = "RFC 0004 DP10"
  controls       = [fr.workshop_records]
  responsibility = "Workshop record blocks: `actor` with a required `auth_required`, `team`, `system`, `owner`, `hotspot`, and workflow `status` (`created`, `planned`, `assigned`, `in_progress`, `review`, `blocked`, `done`, or `informational`), unchanged from v0.4.0. A hotspot `status` is `open` or `resolved`, and `open` when omitted. An open hotspot emits the judgment signal `EM406`."
  decision       = "selected"
  owns_state     = [state.workshop_records]
  origin         = "source"
  cites          = [source.rfc_0004, source.spec]
}

# ---------------------------------------------------------------------------
# Level 1 influences inside the RFC 0004 branch.
# Diagonal cells first, then the off-diagonal cells that RFC 0004 states.
# RFC 0004 gives no complete 10 x 10 matrix. The next section holds the cells
# that follow from its rules.
# ---------------------------------------------------------------------------

influence {
  from             = [dp.qualified_namespace]
  to               = fr.typed_integrity
  effect           = "material"
  mechanism        = "IDs are unique in their spaces, and traversals resolve by exact lookup. Every field states its type, and the validator compares each literal with the bound type."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.board_list]
  to               = fr.board_story
  effect           = "material"
  mechanism        = "The `board.workflows` list selects the story workflows and sets their order."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.chapter_membership]
  to               = fr.chapter_grouping
  effect           = "material"
  mechanism        = "Each chapter owns a membership set. The order of a chapter list has no meaning."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.file_union]
  to               = fr.file_layout
  effect           = "material"
  mechanism        = "The model is the union of the top-level blocks of the member files. No order meaning exists between top-level blocks."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.profile_policy]
  to               = fr.team_policy
  effect           = "material"
  mechanism        = "The profile maps each judgment signal to a severity after core validation."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.optional_titles]
  to               = fr.literal_titles
  effect           = "material"
  mechanism        = "A title is optional literal text. The IR never derives a title from a label."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.pattern_grammar]
  to               = fr.pattern_behavior
  effect           = "material"
  mechanism        = "The workflow keyword selects one pattern grammar. The grammar fixes the allowed elements, the canonical edges, and the scenario shapes."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.external_flag]
  to               = fr.contract_origin
  effect           = "material"
  mechanism        = "The `external` flag of the owning context is the only statement of contract origin."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.canonical_order]
  to               = fr.determinism
  effect           = "material"
  mechanism        = "A per-file formatter and fixed IR sort keys set the order of text and tool output."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.workshop_record_blocks]
  to               = fr.workshop_records
  effect           = "material"
  mechanism        = "Record blocks hold workshop information. No rule turns a record into an edge, a scenario, an order, or a membership."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

# Semantic dependencies (RFC 0004 section 6.2, second table).

influence {
  from             = [dp.qualified_namespace]
  to               = fr.pattern_behavior
  effect           = "material"
  mechanism        = "Elements, edges, and scenario steps name declarations by reference. A rename or a removal of a declaration needs a new binding of its uses. A change of a referenced type needs a new check of literals."
  mechanism_source = "source"
  source           = "Section 6.2, semantic table, FR7/DP1"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.board_story
  effect           = "material"
  mechanism        = "Each board entry is a `workflow.<id>` reference. A rename or a removal of a workflow breaks the entry until an author repairs it."
  mechanism_source = "source"
  source           = "Section 6.2, semantic table, FR2/DP1"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.chapter_grouping
  effect           = "material"
  mechanism        = "Each chapter entry is a workflow reference. A rename or a removal of a workflow breaks the entry until an author repairs it."
  mechanism_source = "source"
  source           = "Section 6.2, semantic table, FR3/DP1"
  cites            = source.rfc_0004
}

influence {
  from    = [dp.pattern_grammar, dp.board_list, dp.chapter_membership]
  to      = fr.typed_integrity
  effect  = "none"
  because = "The pattern rules, the board, and the chapters are projections after binding. They cannot change the upstream declarations."
  source  = "Section 6.2, semantic table, FR1 row"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.file_union]
  to      = fr.typed_integrity
  effect  = "none"
  because = "In the range, layout edits move whole blocks and do not change member discovery. Pure layout edits keep the content that binding reads."
  source  = "Section 6.2 range and section 6.4, declaration union"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.profile_policy]
  to      = fr.typed_integrity
  effect  = "none"
  because = "A profile cannot make a broken reference valid. Profiles cannot change or suppress the core result."
  source  = "Section 5.3, DP1 rows, and section 6.2"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.optional_titles]
  to      = fr.typed_integrity
  effect  = "none"
  because = "Titles cannot rewrite identity."
  source  = "Section 6.2"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.pattern_grammar]
  to      = fr.board_story
  effect  = "none"
  because = "A new workflow stays off-board until an author lists it. A declaration of a new workflow needs no board edit, and the story sequence stays the same."
  source  = "Section 6.2, semantic table, FR2/DP7, and section 5.3, DP7 row"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.chapter_membership, dp.file_union, dp.profile_policy, dp.optional_titles]
  to      = fr.board_story
  effect  = "none"
  because = "The board reads no chapter order and no file order. Profiles cannot change or suppress the core IR. Titles cannot rewrite identity."
  source  = "Section 6.2, local table, FR2 row"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.workshop_record_blocks]
  to      = fr.board_story
  effect  = "none"
  because = "Workshop records add no order."
  source  = "Section 1.2, FR10 criterion"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.pattern_grammar, dp.board_list, dp.file_union, dp.profile_policy, dp.optional_titles, dp.workshop_record_blocks]
  to      = fr.chapter_grouping
  effect  = "none"
  because = "Chapters alone write membership. The pattern rules, the board, the file layout, the profile, the titles, and the workshop records add no membership."
  source  = "Section 6.2, both tables, FR3 row, and section 1.2, FR10 criterion"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.profile_policy, dp.optional_titles]
  to      = fr.file_layout
  effect  = "none"
  because = "Board edits only permute existing entries. Chapters write membership only. Profiles cannot change or suppress the core IR. Titles cannot rewrite identity."
  source  = "Section 6.2, local table, FR4 row"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.optional_titles]
  to      = fr.team_policy
  effect  = "none"
  because = "Chapters write membership only. Layout cannot change content. Titles cannot rewrite identity. The smell rules read edges and scenario placement, not board position."
  source  = "Section 6.2, local table, FR5 row"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.profile_policy]
  to      = fr.literal_titles
  effect  = "none"
  because = "A title is literal text. A board edit does not change titles. Chapters write membership only. Layout cannot change content. Profiles cannot change or suppress the core IR."
  source  = "Section 6.2, local table, FR6 row"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.qualified_namespace]
  to      = fr.literal_titles
  effect  = "none"
  because = "An identity rename does not derive a new title. The IR holds no derived title."
  source  = "Section 1.2, FR6 criterion, and section 2.5"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.board_list, dp.chapter_membership]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "The board and the chapters are projections after binding. No pattern rule reads them."
  source  = "Section 6.2, semantic table, FR7 row"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.external_flag]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "No pattern rule reads the `external` flag. A change of the flag changes only the boundary marks on edges. The `translation` keyword and `EM011` and `EM012` are retired."
  source  = "Section 2.7, section 5.3 DP8 rows, and section 6.3"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.workshop_record_blocks]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "Workshop records add no edges and no scenarios."
  source  = "Section 1.2, FR10 criterion"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.profile_policy]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "The profile assigns severity to judgment signals only. It cannot change core validity."
  source  = "Section 1.2, FR5 criterion"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.pattern_grammar]
  to      = fr.contract_origin
  effect  = "none"
  because = "No workflow keyword and no workflow rule restates the origin of a contract."
  source  = "Section 1.2, FR8 criterion, and section 2.7"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.profile_policy]
  to      = fr.contract_origin
  effect  = "none"
  because = "A profile edit leaves core validity and the IR identical."
  source  = "Section 1.2, FR5 criterion"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.profile_policy]
  to      = fr.determinism
  effect  = "none"
  because = "A profile edit leaves core validity and the IR identical. Policy has no write path to the IR."
  source  = "Section 1.2, FR5 criterion, and section 6.3, FR5 branch"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.profile_policy]
  to      = fr.workshop_records
  effect  = "none"
  because = "A profile edit changes judgment severity and policy status only. Core validity and the IR, with its records, stay identical."
  source  = "Section 1.2, FR5 criterion, and section 5.3, DP5 row"
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.file_union]
  to      = fr.determinism
  effect  = "none"
  because = "Equivalent file layouts give identical ordered IR. No IR sort key uses a file name or a block position."
  source  = "RFC 0004 section 1.2, FR9 criterion, and RFC 0007 section 6.4, FR4 reason"
  under   = context.accepted_edits
  cites   = [source.rfc_0004, source.rfc_0007]
}

# ---------------------------------------------------------------------------
# Level 1 influences that RFC 0004 does not put in a matrix.
# The rules of RFC 0004, the v0.4.0 analysis, and the specification give the
# reasons. A cell without a source for its effect has `origin = "inferred"`.
# ---------------------------------------------------------------------------

influence {
  from    = [dp.external_flag, dp.canonical_order, dp.workshop_record_blocks]
  to      = fr.typed_integrity
  effect  = "none"
  because = "The flag names no declaration. Formatting keeps each reference as written. The namespace owns the IDs of actors, owners, and hotspots, and the record control owns their content only."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0004, source.spec]
}

influence {
  from    = [dp.external_flag, dp.canonical_order]
  to      = fr.board_story
  effect  = "none"
  because = "The board list alone sets the sequence. The formatter keeps the order of the list, the IR sort key for the story follows the board, and no board rule reads the `external` flag."
  source  = "Section 4.2 and section 6.4"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0004
}

influence {
  from    = [dp.external_flag, dp.canonical_order]
  to      = fr.chapter_grouping
  effect  = "none"
  because = "Chapters alone write membership. The formatter keeps chapter lists as written, and no chapter rule reads the `external` flag."
  source  = "Section 4.2 and section 6.4"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0004
}

influence {
  from    = [dp.qualified_namespace, dp.pattern_grammar, dp.external_flag, dp.workshop_record_blocks]
  to      = fr.file_layout
  effect  = "none"
  because = "IDs are global, and every check runs on the union of all files. No name, pattern rule, flag, or record refers to a file or to a block position."
  source  = "Specification, section Model Files"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0004, source.spec]
}

influence {
  from    = [dp.canonical_order]
  to      = fr.file_layout
  effect  = "none"
  because = "The formatter never moves blocks between files. No IR sort key uses a file name or a block position, and no edit of a model changes a sort key."
  source  = "Section 4.2, and RFC 0007 section 6.4, FR4 reason"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0004, source.rfc_0007]
}

influence {
  from             = [dp.pattern_grammar, dp.workshop_record_blocks]
  to               = fr.team_policy
  effect           = "material"
  mechanism        = "The pattern rules emit `EM401` to `EM405`, and an open hotspot emits `EM406`. A content change can change the signals, and thus the policy acceptance, with the profile fixed."
  mechanism_source = "source"
  source           = "Section 6.2: policy acceptance depends on both judgment signals and the profile; and section 6.4, judgment signals"
  cites            = source.rfc_0004
}

influence {
  from    = [dp.qualified_namespace, dp.external_flag, dp.canonical_order]
  to      = fr.team_policy
  effect  = "none"
  because = "No judgment rule reads the `external` flag or the format. In the range, a rename includes the repair of its references, so each edge and each signal stays the same."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0004, source.spec]
}

influence {
  from    = [dp.pattern_grammar, dp.external_flag, dp.canonical_order, dp.workshop_record_blocks]
  to      = fr.literal_titles
  effect  = "none"
  because = "A title is literal text. No pattern rule, flag, or record gives a title, and the formatter never writes one."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0004, source.spec]
}

influence {
  from    = [dp.file_union, dp.optional_titles, dp.canonical_order]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "A layout edit moves whole blocks and keeps their content. No pattern rule reads a title. The formatter keeps edges, steps, and lists as written."
  source  = "Section 6.2 and section 4.2"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0004
}

# The v0.4.0 analysis gives this cell a zero without a reason (FR1.3).
influence {
  from             = [dp.qualified_namespace]
  to               = fr.contract_origin
  effect           = "material"
  mechanism        = "The context in the qualified ID selects the `external` flag that applies. A move of an event to another context, with its references repaired, can change the origin of that event while each flag stays the same."
  mechanism_source = "inferred"
  source           = "Specification, section Workflow Patterns and Canonical Flow: the IR marks each edge with the `external` value of the context of its event"
  cites            = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.optional_titles, dp.canonical_order, dp.workshop_record_blocks]
  to      = fr.contract_origin
  effect  = "none"
  because = "A context alone states whether its contracts come from outside the modeled system. None of these controls writes the `external` flag."
  source  = "Specification, section Language Principles"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0004, source.spec]
}

# The cells of `fr.determinism` use the reading of RFC 0007 section 6.4: a new
# attribute needs a place in the formatter order, and a new IR list needs a
# sort key. An edit of a model alone changes no order rule.
influence {
  from             = [dp.qualified_namespace, dp.board_list, dp.chapter_membership, dp.optional_titles, dp.pattern_grammar, dp.external_flag, dp.workshop_record_blocks]
  to               = fr.determinism
  effect           = "material"
  mechanism        = "The formatter gives each attribute of these controls a place, and the IR gives each of their lists an order: qualified IDs, the board order, or the source order. The formatter and the IR order follow the language."
  mechanism_source = "inferred"
  source           = "RFC 0004 section 6.3, DP9.2; RFC 0007 section 6.4, FR9 reason"
  cites            = [source.rfc_0004, source.rfc_0007]
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.workshop_records
  effect           = "material"
  mechanism        = "`on` and `owner` are references. A rename or a removal of a declaration breaks the record until an author repairs it. A bad attachment is a reference error of the binding."
  mechanism_source = "source"
  source           = "Section 4.4, workshop records, and section 6.4, global ID spaces"
  cites            = source.rfc_0004
}

influence {
  from    = [dp.board_list, dp.chapter_membership, dp.file_union, dp.optional_titles, dp.pattern_grammar, dp.external_flag, dp.canonical_order]
  to      = fr.workshop_records
  effect  = "none"
  because = "The record blocks alone hold workshop information. None of these controls adds or removes a record."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0004, source.spec]
}

# ---------------------------------------------------------------------------
# Level 1 decisions of RFC 0004 (section 6.5).
# The selected control in each decision is the v0.5.0 rule. The other
# candidates are rejected alternatives against the same requirement.
# No source gives success probabilities, so information stays unknown.
# ---------------------------------------------------------------------------

decision "story_order_source" {
  addresses   = [fr.board_story]
  selected    = "board_list"
  provisional = true
  why         = "The explicit board is the selected control. The recommendation is provisional on author effort, reader comprehension, and consumer support. RFC 0004 also did not select a judgment code for off-board workflows, because it brings back a coverage signal like `EM407`, and the IR off-board set already shows these workflows. Measurement: give authors the same editing tasks on single-file and folder models, and count completion time, repair edits, and preserved order."
  cites       = source.rfc_0004

  candidate "board_list" {
    dps = [dp.board_list]
    information { basis = "unknown" }
  }

  candidate "chapter_order" {
    dps = [dp.chapter_order_everywhere]
    information { basis = "unknown" }
  }

  candidate "id_order" {
    dps = [dp.workflow_id_order]
    information { basis = "unknown" }
  }

  candidate "order_numbers" {
    dps = [dp.workflow_order_numbers]
    information { basis = "unknown" }
  }

  candidate "exhaustive_board" {
    dps = [dp.exhaustive_board_list]
    information { basis = "unknown" }
  }

  candidate "appended_unlisted" {
    dps = [dp.board_with_appended_workflows]
    information { basis = "unknown" }
  }
}

dp "chapter_order_everywhere" {
  controls       = [fr.board_story]
  responsibility = "Chapters set the workflow order in every file mode."
  decision       = "rejected"
  why            = "It removes the file-count switch, but it fails the independence of FR2 and FR3. Group edits still reorder the board."
  origin         = "source"
  cites          = source.rfc_0004
}

dp "workflow_id_order" {
  controls       = [fr.board_story]
  responsibility = "The IR sorts workflows by ID, and the model has no board."
  decision       = "rejected"
  why            = "It meets file-layout independence, but it fails the board story need when the desired story differs from ID order."
  origin         = "source"
  cites          = source.rfc_0004
}

dp "workflow_order_numbers" {
  controls       = [fr.board_story]
  responsibility = "Each workflow has an order number."
  decision       = "rejected"
  why            = "It can meet FR2, but it needs tie rules and distributed edits. A list gives one visible permutation."
  origin         = "source"
  cites          = source.rfc_0004
}

dp "exhaustive_board_list" {
  controls       = [fr.board_story]
  responsibility = "The board must list every workflow."
  decision       = "rejected"
  why            = "It meets FR2, but a new workflow fails the board until an author lists it. FR2 then gets an influence from the pattern grammar, and the matrix becomes triangular."
  origin         = "source"
  cites          = source.rfc_0004
}

dp "board_with_appended_workflows" {
  controls       = [fr.board_story]
  responsibility = "The IR appends unlisted workflows to the board in ID order."
  decision       = "rejected"
  why            = "A rename moves an unlisted workflow. Identity then sets order, like derived titles."
  origin         = "source"
  cites          = source.rfc_0004
}

decision "field_binding" {
  addresses   = [fr.typed_integrity]
  selected    = "explicit_types"
  provisional = true
  why         = "Explicit types in a qualified namespace are selected. RFC 0004 also rejected two changes that are not controls of FR1. A removal of typed references and pattern rules can erase matrix entries, but it fails FR1 and FR7 and weakens need N7. A split of FR1 into declaration, lookup, type, and literal children only shows the internal triangular mapping. One leaf is a responsibility boundary, not an improvement of independence."
  cites       = source.rfc_0004

  candidate "explicit_types" {
    dps = [dp.qualified_namespace]
    information { basis = "unknown" }
  }

  candidate "aggregate_resolution" {
    dps = [dp.aggregate_field_resolution]
    information { basis = "unknown" }
  }

  candidate "frozen_inference" {
    dps = [dp.global_inference_frozen_catalog]
    information { basis = "unknown" }
  }
}

dp "aggregate_field_resolution" {
  controls       = [fr.typed_integrity]
  responsibility = "A typeless field resolves through the aggregate of its element."
  decision       = "rejected"
  why            = "It does not cover screens, tables, or scenario steps in the same way. It fails the FR1 criterion across all carriers."
  origin         = "source"
  cites          = source.rfc_0004
}

dp "global_inference_frozen_catalog" {
  controls       = [fr.typed_integrity]
  responsibility = "A typeless field keeps the v0.4.0 global name inference, and the catalog stays frozen."
  decision       = "rejected"
  why            = "It prevents the catalog growth scenario of need N1. It is not a feasible alternative."
  origin         = "source"
  cites          = source.rfc_0004
}

decision "contract_origin_statement" {
  addresses   = [fr.contract_origin]
  selected    = "external_flag_only"
  provisional = true
  why         = "Merge `translation` into `automation` and derive a boundary mark. This meets FR7 and FR8 independently and removes a keyword from the source. Measurement: ask readers to find each translation on the board, with the keyword and with the derived mark only."
  cites       = source.rfc_0004

  candidate "external_flag_only" {
    dps = [dp.external_flag]
    information { basis = "unknown" }
  }

  candidate "translation_cross_check" {
    dps = [dp.translation_keyword_cross_check]
    information { basis = "unknown" }
  }

  candidate "unchecked_keywords" {
    dps = [dp.translation_keyword_unchecked]
    information { basis = "unknown" }
  }

  candidate "translation_only" {
    dps = [dp.translation_keyword_origin]
    information { basis = "unknown" }
  }
}

dp "translation_keyword_cross_check" {
  controls       = [fr.contract_origin]
  responsibility = "Keep the `translation` keyword and the `EM011` and `EM012` rules that compare it with the `external` flag."
  decision       = "rejected"
  why            = "It keeps a redundant control. FR7 keeps an influence from the `external` flag."
  origin         = "source"
  cites          = [source.rfc_0004, source.analysis_v040]
}

dp "translation_keyword_unchecked" {
  controls       = [fr.contract_origin]
  responsibility = "Keep both the `translation` keyword and the `external` flag, and drop the cross-check."
  decision       = "rejected"
  why            = "The mapping is diagonal, but the two statements can disagree without a diagnostic. A model can then show a wrong pattern."
  origin         = "source"
  cites          = source.rfc_0004
}

dp "translation_keyword_origin" {
  controls       = [fr.contract_origin]
  responsibility = "Keep the `translation` keyword and remove the context `external` flag."
  decision       = "rejected"
  why            = "Each workflow then restates the origin. Two workflows can state different origins for one event."
  origin         = "source"
  cites          = source.rfc_0004
}

decision "policy_gate" {
  addresses   = [fr.team_policy]
  selected    = "severity_only"
  provisional = true
  why         = "The profile assigns severity only, and core validity alone gates the IR."
  cites       = [source.rfc_0004, source.analysis_v040]

  candidate "severity_only" {
    dps = [dp.profile_policy]
    information { basis = "unknown" }
  }

  candidate "policy_gates_ir" {
    dps = [dp.policy_gated_ir]
    information { basis = "unknown" }
  }
}

dp "policy_gated_ir" {
  controls       = [fr.team_policy]
  responsibility = "Profiles stay separate, but a policy error still prevents the IR, as in the v0.4.0 implementation."
  decision       = "rejected"
  why            = "It renames responsibilities without removal of the side effect on FR5. An open question can then prevent tools from receiving a model."
  origin         = "source"
  cites          = [source.rfc_0004, source.analysis_v040]
}
