# The parts branch of level 1: groups of chapters (RFC 0010).
#
# This file states the need, the requirement, the control, and every cell of
# the new pair against the other pairs of level 1. It also holds the decision
# with its rejected alternatives. The pattern is the pattern of chapters: the
# group owns a membership set, and the board alone owns the order.

# ---------------------------------------------------------------------------
# Need, requirement, and control
# ---------------------------------------------------------------------------

need "large_model_overview" {
  statement   = "Read a model with many chapters in a few larger groups, without a change to the board or to the chapters."
  stakeholder = stakeholder.model_authors
  origin      = "source"
  cites       = source.rfc_0010
}

fr "part_grouping" {
  alias      = "RFC 0010 FR1"
  parent     = dp.explicit_controls
  need       = need.large_model_overview
  statement  = "Parts: parts group chapters without an effect on story order or on chapter membership."
  bounded_by = [constraint.additive_v0100, constraint.v070_controls_stay, constraint.exact_lookup]
  origin     = "source"
  cites      = source.rfc_0010

  criterion "part_edit_isolated" {
    statement = "An edit of a part leaves the story sequence and the workflows of every chapter unchanged."
    origin    = "source"
    cites     = source.rfc_0010
  }

  criterion "part_list_is_set" {
    statement = "Two lists with the same chapters in a different order give the same IR."
    origin    = "source"
    cites     = source.rfc_0010
  }

  criterion "one_part_for_each_chapter" {
    statement = "A chapter in two parts fails. A chapter in no part is valid and gets no diagnostic."
    origin    = "source"
    cites     = source.rfc_0010
  }
}

dp "part_membership" {
  alias          = "RFC 0010 DP1"
  controls       = [fr.part_grouping]
  responsibility = <<-EOT
    The `part` block. A part owns a membership set of chapters, not an order.
    `chapters` is required, and each entry is a `chapter.<id>` traversal. A
    chapter is in at most one part (`EM019`). A repeated entry is `EM002`. A
    part that lists no chapter is `EM005`. Parts do not nest, and no rule asks
    that each chapter has a part. `title` and `description` are optional. A
    part and a chapter are not attach targets of a record.
  EOT
  decision       = "selected"
  owns_state     = [state.part_membership]
  origin         = "source"
  cites          = [source.rfc_0010, source.spec]
}

# ---------------------------------------------------------------------------
# Row of the new requirement
# ---------------------------------------------------------------------------

influence {
  from             = [dp.part_membership]
  to               = fr.part_grouping
  effect           = "material"
  mechanism        = "Each part owns a membership set of chapters. The order of the list has no meaning."
  mechanism_source = "source"
  cites            = source.rfc_0010
}

influence {
  from             = [dp.qualified_namespace]
  to               = fr.part_grouping
  effect           = "material"
  mechanism        = "Each entry of a part is a chapter reference. A rename or a removal of a chapter breaks the entry until an author repairs it."
  mechanism_source = "source"
  cites            = source.rfc_0010
}

influence {
  from    = [dp.board_list]
  to      = fr.part_grouping
  effect  = "none"
  because = "A board edit adds no chapter to a part and removes none. A view that shows parts in story order reads the board for the order and the parts for the membership."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.chapter_membership]
  to      = fr.part_grouping
  effect  = "none"
  because = "A part names a chapter by its identity and does not read its workflows. The namespace owns the identity, so a removal of a chapter is an effect of the namespace."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.file_union, dp.profile_policy, dp.optional_titles, dp.pattern_grammar, dp.external_flag, dp.canonical_order, dp.workshop_record_blocks]
  to      = fr.part_grouping
  effect  = "none"
  because = "Parts alone write their membership. The file layout, the profile, the titles, the pattern rules, the `external` flag, the formatter, and the workshop records add no membership."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0010, source.rfc_0004]
}

influence {
  from    = [dp.case_list, dp.aggregate_identity, dp.lifecycle_block, dp.evidence_records, dp.decision_record, dp.hotspot_attributes, dp.field_source_block, dp.key_flags]
  to      = fr.part_grouping
  effect  = "none"
  because = "No method fact reads or writes `part`. A part is not an attach target."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0010, source.rfc_0007]
}

influence {
  from    = [dp.error_kind]
  to      = fr.part_grouping
  effect  = "none"
  because = "`error_kind` is an attribute of an error step. A part lists chapters and reads no scenario step."
  under   = context.accepted_edits
  cites   = [source.rfc_0010, source.rfc_0011]
}

influence {
  from    = [dp.semantic_attributes, dp.presentation_blocks]
  to      = fr.part_grouping
  effect  = "none"
  because = "These lists cover the attributes of catalog and workflow elements. Parts alone write their membership."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0010, source.spec]
}

influence {
  from    = [dp.diagnostic_registry, dp.ir_shape]
  to      = fr.part_grouping
  effect  = "none"
  because = "Diagnostics and the IR are outputs. `EM019` keeps its condition in the part control."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0010, source.spec]
}

# ---------------------------------------------------------------------------
# Column of the new control
# ---------------------------------------------------------------------------

influence {
  from    = [dp.part_membership]
  to      = fr.typed_integrity
  effect  = "none"
  because = "A part is a projection after binding. `chapter.<id>` in a part list did not resolve before, each lookup is exact, and no other resolution changes."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.board_story
  effect  = "none"
  because = "The board reads no part. The part list is a set, so a view can take the order of the parts, and of the chapters in a part, only from the board."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.chapter_grouping
  effect  = "none"
  because = "A part lists chapters and no workflows. An edit of a part changes no `workflows` list."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.file_layout
  effect  = "none"
  because = "A part can live in any member file. Its IR sort key is its ID, not a file name or a block position."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.team_policy
  effect  = "none"
  because = "RFC 0010 adds no judgment signal. A chapter outside every part gets no diagnostic, so the profile has nothing to map."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.literal_titles
  effect  = "none"
  because = "A part has an optional literal title. The IR derives none."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.pattern_behavior
  effect  = "none"
  because = "No pattern rule reads a part. A part adds no element, no edge, and no scenario."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.contract_origin
  effect  = "none"
  because = "A part writes no `external` flag and names no context."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0010
}

influence {
  from             = [dp.part_membership]
  to               = fr.determinism
  effect           = "material"
  mechanism        = "`chapters` needs a place in the formatter order. The list of parts and the chapters of each part need a sort key in the IR."
  mechanism_source = "source"
  cites            = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.workshop_records
  effect  = "none"
  because = "A part adds no record, and no record can attach to a part."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.scenario_case
  effect  = "none"
  because = "No case rule reads a part."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.refusal_name
  effect  = "none"
  because = "A part lists chapters only. It reaches no scenario step, so it changes no error kind, no reason text, and no code of a step."
  under   = context.accepted_edits
  cites   = [source.rfc_0010, source.rfc_0011]
}

influence {
  from    = [dp.part_membership]
  to      = fr.stream_identity
  effect  = "none"
  because = "`EM018` reads aggregates and events. It reads no part."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.stream_lifecycle
  effect  = "none"
  because = "No lifecycle rule reads a part."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.element_evidence
  effect  = "none"
  because = "A part is not an attach target. The set of attach targets stays the same."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.decision_records
  effect  = "none"
  because = "A part is not an attach target, and no decision rule reads a part."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.open_record_kinds
  effect  = "none"
  because = "A part is not an attach target, and RFC 0010 adds no value to `concerns`."
  under   = context.accepted_edits
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.field_sources
  effect  = "none"
  because = "A field source reads the edges of one workflow. It reads no part."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.key_flags
  effect  = "none"
  because = "A part holds no field."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0010
}

influence {
  from    = [dp.part_membership]
  to      = fr.stated_facts
  effect  = "none"
  because = "The requirement covers catalog and workflow elements. The `description` of a part belongs to the part and changes no element."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0010, source.spec]
}

influence {
  from    = [dp.part_membership]
  to      = fr.presentation_data
  effect  = "none"
  because = "A part writes no presentation attribute and no `table`."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0010, source.spec]
}

influence {
  from             = [dp.part_membership]
  to               = fr.problem_reports
  effect           = "material"
  mechanism        = "The part control adds one block to the closed schema and one rule with the code `EM019`. It also widens the conditions of `EM002` and `EM005`."
  mechanism_source = "source"
  cites            = source.rfc_0010
}

influence {
  from             = [dp.part_membership]
  to               = fr.tool_model
  effect           = "material"
  mechanism        = "The parts need a list in the IR."
  mechanism_source = "source"
  cites            = source.rfc_0010
}

# ---------------------------------------------------------------------------
# Decision
# ---------------------------------------------------------------------------

decision "chapter_groups" {
  addresses   = [fr.part_grouping]
  selected    = "part_set"
  provisional = true
  why         = "The set keeps the board as the only source of story order, and it gives authors one rule for both group levels. The recommendation is provisional on author effort. Measurement: give authors the same grouping tasks on a model with ten or more chapters, and count completion time and repair edits."
  cites       = source.rfc_0010

  candidate "part_set" {
    dps = [dp.part_membership]
    information { basis = "unknown" }
  }

  candidate "ordered_storyline" {
    dps = [dp.storyline_ordered_list]
    information { basis = "unknown" }
  }

  candidate "part_reference_on_chapter" {
    dps = [dp.chapter_part_reference]
    information { basis = "unknown" }
  }

  candidate "nested_chapters" {
    dps = [dp.chapter_of_chapters]
    information { basis = "unknown" }
  }
}

dp "storyline_ordered_list" {
  controls       = [fr.part_grouping]
  responsibility = "A `storyline` block with an ordered `chapters` list. The board orders the storylines, and the list orders the chapters inside each storyline."
  decision       = "rejected"
  why            = "The list is a second source of story order. A reversed list changes the order of the chapters in a view while the board stays the same. Storyline is also the name of a scenario narrative in the methodology guide. Pull request 9 of the implementation repository proposed this control, and the rest of its design is the base of the selected control."
  origin         = "source"
  cites          = source.rfc_0010
}

influence {
  from             = [dp.storyline_ordered_list]
  to               = fr.board_story
  effect           = "material"
  mechanism        = "A view steps through the chapters in the order of the list. An edit of the list changes the sequence that a reader sees, with the board unchanged."
  mechanism_source = "source"
  cites            = source.rfc_0010
}

dp "chapter_part_reference" {
  controls       = [fr.part_grouping]
  responsibility = "A `part` block without a list, and a `part = part.<id>` attribute on each chapter."
  decision       = "rejected"
  why            = "It makes a chapter in two parts impossible, so it needs no `EM019`. But a change of a group then edits the chapter block, and one block holds two memberships. A reader must search every chapter to see one part. Chapters already list their workflows, so authors would learn two directions for one idea."
  origin         = "source"
  cites          = source.rfc_0010
}

dp "chapter_of_chapters" {
  controls       = [fr.part_grouping]
  responsibility = "A chapter lists workflows or other chapters, to any depth."
  decision       = "rejected"
  why            = "It gives `chapter` two meanings and changes the chapter requirement: `EM005` and `EM014` need new conditions, cycles need a rule, and each tool that reads chapters must handle a tree. No model needs a third level."
  origin         = "source"
  cites          = source.rfc_0010
}

influence {
  from             = [dp.chapter_of_chapters]
  to               = fr.chapter_grouping
  effect           = "material"
  mechanism        = "The members of a chapter are then workflows or chapters, so the chapter membership rules change."
  mechanism_source = "source"
  cites            = source.rfc_0010
}
