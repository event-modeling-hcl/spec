# Level 2 and level 3 branch under the pattern grammar (RFC 0004 DP7).
#
# Level 2 holds the three children of RFC 0004 section 6.3, the issuer branch
# of RFC 0006, and the modeling smells. Each flow edge has one owner at level 2: the edge table
# (`edge_tables`) admits every edge, and the issuer rule (`issuer_edges`) only
# reads the incoming edges of a command. Level 3 decomposes the scenario table
# into the four scenario productions of the specification and the two scenario
# extensions of RFC 0007 (FRA2 and FRA3). RFC 0005 analyzed the two automation
# forms. The two other productions come from the specification section
# "Scenarios".
#
# Each scenario rule has one owner at level 3. The start rule of a view
# scenario (the count of `given` steps) belongs to `empty_history_mark`. The
# `then` command target belongs to `dispatch_steps`. The productions own the
# other targets and counts.

assumption "workflow_identity_fixed" {
  statement = "During an edit of workflow content, the workflow keyword, the element identities, and the referenced targets stay fixed."
  status    = "assumed"
  origin    = "source"
  cites     = source.rfc_0004
}

need "command_issuer" {
  statement   = "Trace each command to the place where someone decides."
  stakeholder = stakeholder.domain_experts
  origin      = "source"
  cites       = source.rfc_0006
}

need "interface_form" {
  statement   = "Tell a user interface from an API."
  stakeholder = stakeholder.tool_authors
  origin      = "source"
  cites       = source.rfc_0006
}

need "automation_action" {
  statement   = "Specify what an automation does."
  stakeholder = stakeholder.domain_experts
  origin      = "source"
  cites       = source.rfc_0005
}

need "todo_list_content" {
  statement   = "Specify the content of a to-do list."
  stakeholder = stakeholder.domain_experts
  origin      = "source"
  cites       = source.rfc_0005
}

# ---------------------------------------------------------------------------
# Level 2: RFC 0004 children of the pattern grammar (section 6.3)
# ---------------------------------------------------------------------------

fr "allowed_elements" {
  alias     = "RFC 0004 FR7.1"
  parent    = dp.pattern_grammar
  statement = "Each element is allowed by the pattern."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "element_allowed" {
    statement = "Each element of a workflow is in the element set of its pattern, or the model fails."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "element_sets" {
  alias          = "RFC 0004 DP7.1"
  controls       = [fr.allowed_elements]
  responsibility = "The element set of each pattern. A `state_change` holds `screen` and `command`. A `state_view` holds `readmodel` and `screen`. An `automation` holds `readmodel`, `processor`, and `command`. Each pattern also holds `scenario`, `field_source`, `table`, and `screen_image`. Another block is `EM004`."
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0004, source.spec]
}

fr "canonical_edges" {
  alias     = "RFC 0004 FR7.2"
  parent    = dp.pattern_grammar
  statement = "Each edge uses its canonical spelling and direction."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "canonical_spelling" {
    statement = "Each edge has one spelling from source to target. A reverse spelling fails."
    origin    = "source"
    cites     = [source.rfc_0004, source.spec]
  }
}

dp "edge_tables" {
  alias          = "RFC 0004 DP7.2"
  controls       = [fr.canonical_edges]
  responsibility = "The edge table of each pattern. It admits each flow edge, with the edges `screen.to -> command` and `processor.to -> command`. It fixes which block holds `from` and which block holds `to` for each pair of element kinds. `EM201` rejects every other edge, for both screen kinds."
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0004, source.spec]
}

fr "scenario_fit" {
  alias     = "RFC 0004 FR7.3"
  parent    = dp.pattern_grammar
  statement = "Each scenario step fits the pattern."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "steps_fit_pattern" {
    statement = "Each step has exactly one typed target of a kind that the pattern allows, with the step counts of the pattern. In an `automation`, the form of the scenario also selects the targets and the counts."
    origin    = "source"
    cites     = [source.rfc_0004, source.spec]
  }
}

dp "scenario_tables" {
  alias          = "RFC 0004 DP7.3"
  controls       = [fr.scenario_fit]
  responsibility = "The scenario table of each pattern, with targets and counts. A wrong step count is `EM301`. A step without exactly one target is `EM302`. A target kind that the table does not allow is `EM303`. Scenario rules read the workflow keyword and the step target kinds, not the edges. Steps can appear in any order, and a `comment` block has no rule."
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0004, source.spec]
}

influence {
  from             = [dp.element_sets]
  to               = fr.allowed_elements
  effect           = "material"
  mechanism        = "The element set of the pattern admits or rejects each element kind."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.edge_tables]
  to               = fr.canonical_edges
  effect           = "material"
  mechanism        = "The edge table checks the spelling and the direction for each pair of element kinds."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.scenario_tables]
  to               = fr.scenario_fit
  effect           = "material"
  mechanism        = "The scenario table fixes the allowed targets and the counts of `given`, `when`, and `then` steps for each pattern."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from     = [dp.edge_tables, dp.scenario_tables]
  to       = fr.allowed_elements
  effect   = "none"
  because  = "Edge rules check the spelling for a pair of element kinds, and scenario rules check step targets. Neither adds or removes an element."
  source   = "Section 6.3, FR7 matrix"
  under    = context.accepted_edits
  holds_if = [assumption.workflow_identity_fixed]
  origin   = "inferred"
  cites    = source.rfc_0004
}

influence {
  from     = [dp.element_sets]
  to       = fr.canonical_edges
  effect   = "none"
  because  = "The addition of an element adds no edge."
  source   = "Section 6.3, FR7 matrix"
  under    = context.accepted_edits
  holds_if = [assumption.workflow_identity_fixed]
  cites    = source.rfc_0004
}

influence {
  from     = [dp.scenario_tables]
  to       = fr.canonical_edges
  effect   = "none"
  because  = "Scenarios add no edges."
  source   = "Section 6.3, FR7 matrix"
  under    = context.accepted_edits
  holds_if = [assumption.workflow_identity_fixed]
  cites    = source.rfc_0004
}

influence {
  from     = [dp.element_sets]
  to       = fr.scenario_fit
  effect   = "none"
  because  = "The addition of an element adds no scenario step."
  source   = "Section 6.3, FR7 matrix"
  under    = context.accepted_edits
  holds_if = [assumption.workflow_identity_fixed]
  cites    = source.rfc_0004
}

influence {
  from     = [dp.edge_tables]
  to       = fr.scenario_fit
  effect   = "none"
  because  = "Scenario rules use the pattern, the step, and the target kind. They do not read edges."
  source   = "Section 6.3, FR7 matrix, and `scenarioTargetAllowed` in the implementation"
  under    = context.accepted_edits
  holds_if = [assumption.workflow_identity_fixed]
  cites    = source.rfc_0004
}

# ---------------------------------------------------------------------------
# Level 2: issuer branch of a command (RFC 0006 section 6)
# ---------------------------------------------------------------------------

fr "command_issuer" {
  alias      = "RFC 0006 FR1"
  parent     = dp.pattern_grammar
  need       = need.command_issuer
  statement  = "Each command that a person or a client sends has one issuer element."
  bounded_by = [constraint.v070_core_validity, constraint.no_new_keyword, constraint.json_schema_unchanged]
  origin     = "source"
  cites      = source.rfc_0006

  criterion "one_issuer" {
    statement = "The issuer is the source of an incoming flow edge of the command."
    origin    = "source"
    cites     = source.rfc_0006
  }
}

dp "issuer_edges" {
  alias          = "RFC 0006 DP1"
  controls       = [fr.command_issuer]
  responsibility = "The issuer rule: the source of the incoming flow edge of a command is its issuer, a `screen` or a `processor`. Both screen kinds issue commands through the same edge."
  decision       = "selected"
  why            = "RFC 0006 analyzed the issuer branch alone and gave it the edges `screen.to -> command` and `processor.to -> command`. In this model the edge table owns these edges. Two owners of one edge form a cycle between `canonical_edges` and `command_issuer`. With one owner, the edge table comes first and the issuer rule follows."
  origin         = "source"
  cites          = [source.rfc_0006, source.spec]
}

fr "issuer_actor" {
  alias     = "RFC 0006 FR2"
  parent    = dp.pattern_grammar
  need      = need.command_issuer
  statement = "The issuer names one actor."
  origin    = "source"
  cites     = source.rfc_0006

  criterion "names_actor" {
    statement = "The screen that issues a command names one actor."
    origin    = "source"
    cites     = source.rfc_0006
  }
}

dp "screen_actor" {
  alias          = "RFC 0006 DP2"
  controls       = [fr.issuer_actor]
  responsibility = "The `actor` attribute on the screen."
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0006, source.spec]
}

fr "interface_form" {
  alias     = "RFC 0006 FR3"
  parent    = dp.pattern_grammar
  need      = need.interface_form
  statement = "A consumer reads the form of the interface from the IR, without a heuristic."
  origin    = "source"
  cites     = source.rfc_0006

  criterion "form_in_ir" {
    statement = "The IR holds the effective kind of each screen in `screen_kind`: `ui` when `kind` is omitted, or the stated value."
    origin    = "source"
    cites     = [source.rfc_0006, source.spec]
  }
}

dp "screen_kind" {
  alias          = "RFC 0006 DP3"
  controls       = [fr.interface_form]
  responsibility = "The `kind` attribute on `screen`, `ui` by default or `api`. Another string is `EM008`. A value that is not a string is `EM007`. `kind` on another block is `EM000`."
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0006, source.spec]
}

fr "interface_address" {
  alias     = "RFC 0006 FR4"
  parent    = dp.pattern_grammar
  need      = need.interface_form
  statement = "The model records the address of the interface: a route for an API, a wireframe or a prototype for a user interface."
  origin    = "source"
  cites     = source.rfc_0006

  criterion "address_recorded" {
    statement = "A screen can carry `api_endpoint` and `prototype`. A `screen_image` block attaches a wireframe or a mockup to the workflow through its `url`."
    origin    = "source"
    cites     = [source.rfc_0006, source.spec]
  }
}

dp "interface_address" {
  alias          = "RFC 0006 DP4"
  controls       = [fr.interface_address]
  responsibility = "The semantic attribute `api_endpoint`, the presentation attribute `prototype`, and the presentation block `screen_image`."
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0006, source.spec]
}

fr "missing_issuer_report" {
  alias     = "RFC 0006 FR5"
  parent    = dp.pattern_grammar
  need      = need.command_issuer
  statement = "The validator reports a command without an issuer."
  origin    = "source"
  cites     = source.rfc_0006

  criterion "reports_missing_issuer" {
    statement = "A command with no incoming flow and no `external_trigger = true` gets `EM404`. `api_endpoint` alone is not a reason."
    origin    = "source"
    cites     = [source.rfc_0006, source.spec]
  }
}

dp "issuer_signal_rule" {
  alias          = "RFC 0006 DP5"
  controls       = [fr.missing_issuer_report]
  responsibility = "The `EM404` judgment rule over incoming edges and `external_trigger`. It does not read `api_endpoint`."
  decision       = "selected"
  owns_state     = [state.issuer_signals]
  origin         = "source"
  cites          = [source.rfc_0006, source.spec]
}

influence {
  from             = [dp.issuer_edges]
  to               = fr.command_issuer
  effect           = "material"
  mechanism        = "The source of the incoming `screen.to` or `processor.to` edge is the issuer of the command."
  mechanism_source = "source"
  cites            = source.rfc_0006
}

influence {
  from             = [dp.screen_actor]
  to               = fr.issuer_actor
  effect           = "material"
  mechanism        = "The `actor` attribute on the screen names the actor."
  mechanism_source = "source"
  cites            = source.rfc_0006
}

influence {
  from             = [dp.screen_kind]
  to               = fr.interface_form
  effect           = "material"
  mechanism        = "The IR copies the effective `kind` of the screen into `screen_kind`."
  mechanism_source = "source"
  cites            = source.rfc_0006
}

influence {
  from             = [dp.interface_address]
  to               = fr.interface_address
  effect           = "material"
  mechanism        = "`api_endpoint` holds the route, `prototype` holds the prototype, and a `screen_image` holds the wireframe."
  mechanism_source = "source"
  cites            = source.rfc_0006
}

influence {
  from             = [dp.issuer_signal_rule]
  to               = fr.missing_issuer_report
  effect           = "material"
  mechanism        = "`EM404` reports a command without an incoming edge and without `external_trigger = true`."
  mechanism_source = "source"
  cites            = source.rfc_0006
}

influence {
  from             = [dp.issuer_edges]
  to               = fr.issuer_actor
  effect           = "material"
  mechanism        = "The actor is on the screen that the edge selects."
  mechanism_source = "source"
  cites            = source.rfc_0006
}

influence {
  from             = [dp.screen_kind]
  to               = fr.interface_address
  effect           = "material"
  mechanism        = "The kind decides whether the address is a route or a picture."
  mechanism_source = "source"
  cites            = source.rfc_0006
}

influence {
  from             = [dp.issuer_edges]
  to               = fr.missing_issuer_report
  effect           = "material"
  mechanism        = "`EM404` reads the incoming edges of the command."
  mechanism_source = "source"
  cites            = source.rfc_0006
}

influence {
  from    = [dp.screen_kind]
  to      = fr.command_issuer
  effect  = "none"
  because = "Both kinds of screen issue commands through the same edge."
  under   = context.accepted_edits
  cites   = source.rfc_0006
}

influence {
  from    = [dp.interface_address]
  to      = fr.missing_issuer_report
  effect  = "none"
  because = "`EM404` no longer reads `api_endpoint`. In v0.6.0 this cell was material, and `EM404` was not able to detect a missing issuer."
  under   = context.accepted_edits
  cites   = source.rfc_0006
}

influence {
  from    = [dp.screen_actor, dp.interface_address, dp.issuer_signal_rule]
  to      = fr.command_issuer
  effect  = "none"
  because = "The issuer is the source of the incoming edge. The actor, the address attributes, and the `EM404` rule do not add or remove an edge."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0006
}

influence {
  from    = [dp.screen_kind, dp.interface_address, dp.issuer_signal_rule]
  to      = fr.issuer_actor
  effect  = "none"
  because = "The `actor` attribute is independent of the screen kind and the address. The `EM404` rule reads edges, not the actor."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0006
}

influence {
  from    = [dp.issuer_edges, dp.screen_actor, dp.interface_address, dp.issuer_signal_rule]
  to      = fr.interface_form
  effect  = "none"
  because = "The IR reads the form from `kind` alone. Edges, the actor, the address, and `EM404` do not set it."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0006
}

influence {
  from    = [dp.issuer_edges, dp.screen_actor, dp.issuer_signal_rule]
  to      = fr.interface_address
  effect  = "none"
  because = "The address attributes do not depend on edges, on the actor, or on `EM404`."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0006
}

influence {
  from    = [dp.screen_actor, dp.screen_kind]
  to      = fr.missing_issuer_report
  effect  = "none"
  because = "`EM404` reads incoming edges and `external_trigger` only. It does not read the actor or the kind."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0006
}

# Cross cells between the RFC 0004 children and the issuer branch. No RFC gives
# a matrix for them. The cells follow from the rules of both branches.

influence {
  from    = [dp.screen_actor, dp.screen_kind, dp.interface_address, dp.issuer_signal_rule]
  to      = fr.allowed_elements
  effect  = "none"
  because = "The actor and the kind are attributes of a screen, and `EM404` is a judgment signal. The element set alone decides whether a pattern permits the block `screen_image` of the address control."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0006, source.spec]
}

influence {
  from    = [dp.screen_actor, dp.interface_address, dp.issuer_signal_rule]
  to      = fr.canonical_edges
  effect  = "none"
  because = "An actor and an address are not edges. `EM404` reads the incoming edges and changes none."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.rfc_0004, source.rfc_0006]
}

influence {
  from             = [dp.element_sets]
  to               = fr.command_issuer
  effect           = "material"
  mechanism        = "The element set decides which commands a workflow holds. An added command has no incoming edge and thus no issuer, until an author adds the edge."
  mechanism_source = "inferred"
  source           = "RFC 0004 section 6.3: \"Adding an element adds no edge and no scenario step.\""
  cites            = [source.rfc_0004, source.rfc_0006]
}

influence {
  from     = [dp.element_sets, dp.scenario_tables]
  to       = fr.issuer_actor
  effect   = "none"
  because  = "The criterion covers the screen that issues a command, and the actor is an attribute of that screen. A command without a screen is outside the criterion. No element set and no scenario rule sets the actor."
  under    = context.accepted_edits
  holds_if = [assumption.workflow_identity_fixed]
  origin   = "inferred"
  cites    = [source.rfc_0004, source.rfc_0006]
}

influence {
  from     = [dp.element_sets, dp.scenario_tables]
  to       = fr.interface_form
  effect   = "none"
  because  = "The IR reads the form from `kind` alone. No element set and no scenario rule sets it."
  under    = context.accepted_edits
  holds_if = [assumption.workflow_identity_fixed]
  origin   = "inferred"
  cites    = [source.rfc_0004, source.rfc_0006]
}

influence {
  from             = [dp.element_sets]
  to               = fr.interface_address
  effect           = "material"
  mechanism        = "The element set decides whether a pattern permits a screen or a `screen_image`. Without the block, the workflow cannot hold its address or its wireframe (`EM004`)."
  mechanism_source = "inferred"
  cites            = [source.rfc_0006, source.spec]
}

influence {
  from     = [dp.scenario_tables]
  to       = fr.interface_address
  effect   = "none"
  because  = "The address attributes stand on a screen or in a `screen_image`. No scenario rule sets them."
  under    = context.accepted_edits
  holds_if = [assumption.workflow_identity_fixed]
  origin   = "inferred"
  cites    = [source.rfc_0004, source.rfc_0006]
}

influence {
  from             = [dp.element_sets]
  to               = fr.missing_issuer_report
  effect           = "material"
  mechanism        = "`EM404` tests each command. An added command without an incoming edge gets a new `EM404`, while each existing edge stays the same."
  mechanism_source = "inferred"
  cites            = [source.spec, source.rfc_0004, source.rfc_0006]
}

influence {
  from             = [dp.edge_tables]
  to               = fr.command_issuer
  effect           = "material"
  mechanism        = "The edge table admits the edges that can enter a command. A change of these edges changes which elements can be the issuer."
  mechanism_source = "inferred"
  source           = "Specification, section Workflow Patterns and Canonical Flow"
  cites            = [source.spec, source.rfc_0006]
}

influence {
  from             = [dp.edge_tables]
  to               = fr.issuer_actor
  effect           = "material"
  mechanism        = "The actor is on the screen that issues the command. The edge table admits the edge from that screen."
  mechanism_source = "inferred"
  source           = "RFC 0006 section 6, FR2 under DP1"
  cites            = source.rfc_0006
}

influence {
  from             = [dp.edge_tables]
  to               = fr.missing_issuer_report
  effect           = "material"
  mechanism        = "`EM404` reads the incoming edges of a command. The edge table decides which edges can exist."
  mechanism_source = "inferred"
  source           = "RFC 0006 section 6, FR5 under DP1"
  cites            = source.rfc_0006
}

influence {
  from    = [dp.edge_tables]
  to      = fr.interface_form
  effect  = "none"
  because = "The IR reads the form from `kind` alone. Edges do not set it."
  source  = "RFC 0006 section 6, FR3 under DP1"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0006
}

influence {
  from    = [dp.edge_tables]
  to      = fr.interface_address
  effect  = "none"
  because = "The address attributes do not depend on edges."
  source  = "RFC 0006 section 6, FR4 under DP1"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.rfc_0006
}

influence {
  from    = [dp.issuer_edges]
  to      = fr.canonical_edges
  effect  = "none"
  because = "The issuer rule reads the incoming edges of a command. It admits no edge and fixes no spelling. The edge table owns both."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0006]
}

influence {
  from    = [dp.issuer_edges]
  to      = fr.allowed_elements
  effect  = "none"
  because = "The issuer rule reads edges. It adds no element to a pattern and removes none."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0006]
}

influence {
  from     = [dp.issuer_edges, dp.screen_actor, dp.screen_kind, dp.interface_address, dp.issuer_signal_rule]
  to       = fr.scenario_fit
  effect   = "none"
  because  = "Scenario rules depend on the workflow keyword and the step target kind, not on the workflow's edges. A screen is never a step target, so its actor, kind, and address are not read. `EM404` is a judgment signal and sets no scenario rule."
  source   = "Specification, section Scenarios"
  under    = context.accepted_edits
  holds_if = [assumption.workflow_identity_fixed]
  origin   = "inferred"
  cites    = source.spec
}

influence {
  from    = [dp.screen_kind]
  to      = fr.canonical_edges
  effect  = "none"
  because = "An API screen uses the same flow edges as a UI screen. The edge table does not change, and `EM201` applies to both kinds."
  source  = "Specification, section Workflow Patterns and Canonical Flow; RFC 0006 section 2.2"
  under   = context.accepted_edits
  origin  = "source"
  cites   = [source.spec, source.rfc_0006]
}

influence {
  from     = [dp.scenario_tables]
  to       = fr.command_issuer
  effect   = "none"
  because  = "The issuer is the source of an incoming flow edge, and scenarios add no edges. A dispatch assertion does not need an edge from the processor, and a tool must not infer a dispatch path from it."
  source   = "RFC 0004 section 6.3; RFC 0006 section 6; specification, section Dispatch Assertions, rule 6"
  under    = context.accepted_edits
  holds_if = [assumption.workflow_identity_fixed]
  origin   = "inferred"
  cites    = [source.rfc_0004, source.rfc_0006, source.spec]
}

influence {
  from     = [dp.scenario_tables]
  to       = fr.missing_issuer_report
  effect   = "none"
  because  = "`EM404` reads only the incoming flow edges and `external_trigger`. Scenarios add no edges."
  source   = "RFC 0006 section 4; RFC 0004 section 6.3"
  under    = context.accepted_edits
  holds_if = [assumption.workflow_identity_fixed]
  origin   = "inferred"
  cites    = [source.rfc_0006, source.rfc_0004]
}

# ---------------------------------------------------------------------------
# Level 2: modeling smells of the pattern rules (RFC 0004 section 4.4)
#
# RFC 0004 gives the signals `EM401` to `EM405` to the pattern rules. The
# issuer branch owns `EM404`. The two requirements here own the other four.
# The severity of each signal belongs to `severity_map`.
# ---------------------------------------------------------------------------

fr "connection_signals" {
  parent    = dp.pattern_grammar
  need      = need.early_mistakes
  statement = "The validator reports each element that connects to several elements where one is the usual shape."
  origin    = "inferred"
  cites     = [source.spec, source.rfc_0004]

  criterion "reports_wide_connection" {
    statement = "A screen that connects to several commands gets `EM401`. A command that emits several events gets `EM402`. A read model that consumes several events gets `EM403`. An element with one connection gets none of these signals. The core validity of the model stays the same."
    origin    = "source"
    cites     = source.spec
  }
}

dp "connection_rules" {
  controls       = [fr.connection_signals]
  responsibility = "Three judgment rules that count the canonical edges of one element: `EM401` (bed) over `screen.to`, `EM402` (left chair) over `command.to`, and `EM403` (right chair) over `readmodel.from`. Each rule emits its signal at two or more edges. Both screen kinds count."
  decision       = "selected"
  owns_state     = [state.connection_signals]
  origin         = "source"
  cites          = [source.spec, source.rfc_0004, source.rfc_0006]
}

fr "scenario_spread_signal" {
  parent     = dp.pattern_grammar
  need       = need.early_mistakes
  statement  = "The validator reports a model that specifies only one of its workflows with scenarios."
  bounded_by = [constraint.v081_core_validity]
  origin     = "inferred"
  cites      = [source.spec, source.rfc_0004]

  criterion "reports_one_sided_scenarios" {
    statement = "With two or more workflows and two or more scenarios, `EM405` appears when one workflow holds every scenario and the others hold none. It does not appear when two workflows hold scenarios, when the model has fewer than two scenarios, or when the model has one workflow."
    origin    = "source"
    cites     = [source.spec, source.rfc_0009]
  }
}

dp "scenario_spread_rule" {
  controls       = [fr.scenario_spread_signal]
  responsibility = "The `EM405` (shelf) judgment rule. It counts the scenarios of each workflow, and it needs two or more scenarios in the model. View form scenarios count like other scenarios."
  decision       = "selected"
  owns_state     = [state.scenario_spread_signal]
  origin         = "source"
  cites          = [source.spec, source.rfc_0005, source.rfc_0009]
}

decision "shelf_minimum" {
  addresses   = [fr.scenario_spread_signal]
  selected    = "two_scenarios"
  provisional = true
  why         = "The first scenario of a model is always in one workflow, so it shows no uneven spread. Two is the smallest number of scenarios that can be spread over two workflows."
  cites       = source.rfc_0009

  candidate "two_scenarios" {
    dps = [dp.scenario_spread_rule]
    information { basis = "unknown" }
  }

  candidate "no_minimum" {
    dps = [dp.shelf_without_minimum]
    information { basis = "unknown" }
  }
}

dp "shelf_without_minimum" {
  controls       = [fr.scenario_spread_signal]
  responsibility = "The `EM405` rule of v0.8.0, which also applies to a model with exactly one scenario."
  decision       = "rejected"
  why            = "The first scenario of each model with several workflows then gives a signal that the author cannot prevent."
  origin         = "source"
  cites          = source.rfc_0009
}

influence {
  from             = [dp.connection_rules]
  to               = fr.connection_signals
  effect           = "material"
  mechanism        = "Each rule counts the edges of one element and emits its signal at two or more. The specification states this number. It comes from the `emhcl` implementation and, for `EM401`, from RFC 0006. The method contract uses higher numbers for its own review, and that review is no rule of the validator."
  mechanism_source = "inferred"
  source           = "RFC 0006 section 5.4, row `EM401`"
  cites            = [source.spec, source.rfc_0006]
}

influence {
  from             = [dp.scenario_spread_rule]
  to               = fr.scenario_spread_signal
  effect           = "material"
  mechanism        = "The rule compares the scenario counts of all workflows and emits `EM405`."
  mechanism_source = "source"
  cites            = source.spec
}

influence {
  from             = [dp.edge_tables]
  to               = fr.connection_signals
  effect           = "material"
  mechanism        = "The rules count canonical edges. The edge table decides which edges can exist and which block holds them."
  mechanism_source = "inferred"
  cites            = source.spec
}

influence {
  from             = [dp.scenario_tables]
  to               = fr.scenario_spread_signal
  effect           = "material"
  mechanism        = "The rule counts scenarios. The scenario table decides which scenario forms a workflow can hold."
  mechanism_source = "inferred"
  cites            = [source.spec, source.rfc_0005]
}

influence {
  from    = [dp.element_sets, dp.scenario_tables, dp.issuer_edges, dp.screen_actor, dp.screen_kind, dp.interface_address, dp.issuer_signal_rule, dp.scenario_spread_rule]
  to      = fr.connection_signals
  effect  = "none"
  because = "The rules read edges only. An element, a scenario, an actor, a kind, or an address adds no edge, and the other rules only read the workflow. `EM401` applies to both screen kinds."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004, source.rfc_0006]
}

influence {
  from    = [dp.element_sets, dp.edge_tables, dp.issuer_edges, dp.screen_actor, dp.screen_kind, dp.interface_address, dp.issuer_signal_rule, dp.connection_rules]
  to      = fr.scenario_spread_signal
  effect  = "none"
  because = "The rule reads the number of workflows and their scenario counts. The declaration of a workflow belongs to the parent control. No element, edge, screen attribute, or other rule adds a workflow or a scenario."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.connection_rules, dp.scenario_spread_rule]
  to      = fr.allowed_elements
  effect  = "none"
  because = "A signal rejects no element. The rules read the workflow and change nothing."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.connection_rules, dp.scenario_spread_rule]
  to      = fr.canonical_edges
  effect  = "none"
  because = "The rules count edges or scenarios. They admit no edge and fix no spelling."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.connection_rules, dp.scenario_spread_rule]
  to      = fr.scenario_fit
  effect  = "none"
  because = "A signal is not a scenario rule. It changes no step target and no step count."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.connection_rules, dp.scenario_spread_rule]
  to      = fr.command_issuer
  effect  = "none"
  because = "The rules add no edge and remove none, so the issuer of each command stays the same."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.connection_rules, dp.scenario_spread_rule]
  to      = fr.issuer_actor
  effect  = "none"
  because = "The rules do not read or write the actor of a screen."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.connection_rules, dp.scenario_spread_rule]
  to      = fr.interface_form
  effect  = "none"
  because = "The IR reads the form from `kind` alone. A signal does not set it."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.connection_rules, dp.scenario_spread_rule]
  to      = fr.interface_address
  effect  = "none"
  because = "The rules do not read or write the address attributes."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

influence {
  from    = [dp.connection_rules, dp.scenario_spread_rule]
  to      = fr.missing_issuer_report
  effect  = "none"
  because = "`EM404` has its own condition. The other signals do not change it."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0004]
}

# ---------------------------------------------------------------------------
# Level 3: scenario productions under the scenario table
# ---------------------------------------------------------------------------

fr "state_change_scenarios" {
  alias     = "Spec, state change scenario"
  parent    = dp.scenario_tables
  need      = need.precise_behavior
  statement = "A `state_change` scenario states which event or error follows a command."
  origin    = "inferred"
  cites     = source.spec

  criterion "state_change_shape" {
    statement = "Zero or more event `given` steps, exactly one command `when` step, and one or more `then` steps with an event or an error."
    origin    = "source"
    cites     = source.spec
  }
}

dp "state_change_production" {
  controls       = [fr.state_change_scenarios]
  responsibility = "The `state_change_scenario` production and its row in the scenario table."
  decision       = "selected"
  origin         = "inferred"
  cites          = source.spec
}

fr "state_view_scenarios" {
  alias     = "Spec, state view scenario"
  parent    = dp.scenario_tables
  need      = need.precise_behavior
  statement = "A `state_view` scenario states the content of a read model after given events."
  origin    = "inferred"
  cites     = source.spec

  criterion "state_view_shape" {
    statement = "Event `given` steps, no `when` step, and one or more `then` steps with a read model or an error. The start rule of a view scenario owns the count of `given` steps."
    origin    = "source"
    cites     = source.spec
  }
}

dp "state_view_production" {
  controls       = [fr.state_view_scenarios]
  responsibility = "The `state_view_scenario` production and its row in the scenario table, except the count of `given` steps. `expect_empty_list` on a `then` step states that the read model is empty."
  decision       = "selected"
  origin         = "inferred"
  cites          = source.spec
}

fr "automation_action_scenarios" {
  alias      = "RFC 0005 FR1"
  parent     = dp.scenario_tables
  need       = need.automation_action
  statement  = "An automation scenario states which event, error, or issued command follows when the processor or the command acts."
  bounded_by = [constraint.view_form_additive, constraint.no_new_keyword]
  origin     = "source"
  cites      = [source.rfc_0005, source.spec]

  criterion "action_targets_legal" {
    statement = "The validator makes sure that the targets of an action form scenario are legal: zero or more `given` steps with an event or a read model, one `when` step with a processor or a command, and one or more `then` steps. A `then` step with an event or an error is legal. The dispatch rule owns a `then` step with a command."
    origin    = "source"
    cites     = [source.rfc_0005, source.spec]
  }
}

dp "action_form" {
  alias          = "RFC 0005 DP1"
  controls       = [fr.automation_action_scenarios]
  responsibility = "The action form scenario. A scenario with one `when` step is an action form scenario. The form fixes the `given` and `when` targets and the event and error targets of `then` steps."
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0005, source.spec]
}

fr "automation_view_scenarios" {
  alias      = "RFC 0005 FR2"
  parent     = dp.scenario_tables
  need       = need.todo_list_content
  statement  = "An automation scenario states which rows a to-do list holds after given events. The list can be empty."
  bounded_by = [constraint.view_form_additive, constraint.no_new_keyword, constraint.read_model_in_automation]
  origin     = "source"
  cites      = source.rfc_0005

  criterion "list_content_targets_legal" {
    statement = "The validator makes sure that the targets of a view form scenario are legal: event `given` steps, no `when` step, and one or more `then` steps with a read model of the same automation or an error. The start rule of a view scenario owns the count of `given` steps."
    origin    = "source"
    cites     = [source.rfc_0005, source.spec]
  }
}

dp "view_form" {
  alias          = "RFC 0005 DP2"
  controls       = [fr.automation_view_scenarios]
  responsibility = "The view form scenario. A scenario without a `when` step is a view form scenario. It does not run the processor and does not issue a command. The form fixes the targets and the `when` and `then` counts, except the count of `given` steps. `expect_empty_list` on a `then` step states that the read model is empty."
  decision       = "selected"
  bounded_by     = [constraint.read_model_in_automation]
  origin         = "source"
  cites          = [source.rfc_0005, source.spec]
}

influence {
  from             = [dp.state_change_production]
  to               = fr.state_change_scenarios
  effect           = "material"
  mechanism        = "The production fixes the targets and the counts of the steps of a `state_change` scenario."
  mechanism_source = "source"
  cites            = source.spec
}

influence {
  from             = [dp.state_view_production]
  to               = fr.state_view_scenarios
  effect           = "material"
  mechanism        = "The production fixes the targets and the counts of the steps of a `state_view` scenario."
  mechanism_source = "source"
  cites            = source.spec
}

influence {
  from             = [dp.action_form]
  to               = fr.automation_action_scenarios
  effect           = "material"
  mechanism        = "The action form fixes the legal targets when the processor or the command acts."
  mechanism_source = "source"
  cites            = source.rfc_0005
}

influence {
  from             = [dp.view_form]
  to               = fr.automation_view_scenarios
  effect           = "material"
  mechanism        = "The view form fixes the legal targets for the content of a read model of the same automation."
  mechanism_source = "source"
  cites            = source.rfc_0005
}

influence {
  from    = [dp.view_form]
  to      = fr.automation_action_scenarios
  effect  = "none"
  because = "A view form scenario never runs the processor, so it cannot change what an action form scenario asserts. The count of `when` steps selects the form, and one scenario cannot belong to both forms."
  under   = context.accepted_edits
  cites   = source.rfc_0005
}

influence {
  from    = [dp.action_form]
  to      = fr.automation_view_scenarios
  effect  = "none"
  because = "An action form scenario never ends in a read model, so it cannot change what the list contains. The count of `when` steps selects the form."
  under   = context.accepted_edits
  cites   = source.rfc_0005
}

influence {
  from    = [dp.state_view_production, dp.action_form, dp.view_form]
  to      = fr.state_change_scenarios
  effect  = "none"
  because = "The workflow keyword selects one production for all scenarios of a workflow. Another production applies only to workflows with another keyword."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.state_change_production, dp.action_form, dp.view_form]
  to      = fr.state_view_scenarios
  effect  = "none"
  because = "The workflow keyword selects one production for all scenarios of a workflow. Another production applies only to workflows with another keyword."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.state_change_production, dp.state_view_production]
  to      = fr.automation_action_scenarios
  effect  = "none"
  because = "The workflow keyword selects one production for all scenarios of a workflow. The `state_change` and `state_view` productions do not apply to an automation."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.state_change_production, dp.state_view_production]
  to      = fr.automation_view_scenarios
  effect  = "none"
  because = "The workflow keyword selects one production for all scenarios of a workflow. The `state_change` and `state_view` productions do not apply to an automation."
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

# ---------------------------------------------------------------------------
# Level 3: scenario extensions of RFC 0007 (FRA2 and FRA3)
# RFC 0007 section 6.4 calls their link to the pattern grammar a parent and
# child link. A note in RFC 0007 section 6.5 gives this placement.
# ---------------------------------------------------------------------------

fr "empty_view_history" {
  alias      = "RFC 0007 FRA2"
  parent     = dp.scenario_tables
  need       = need.typed_behavior_scenarios
  statement  = "A view scenario can state the read model before any event."
  bounded_by = [constraint.additive_v080, constraint.v070_controls_stay]
  origin     = "source"
  cites      = source.rfc_0007

  criterion "empty_start_stated" {
    statement = "A `state_view` scenario or an automation view form scenario with `empty_history = true` and no `given` step is valid."
    origin    = "source"
    cites     = source.rfc_0007
  }

  criterion "missing_given_fails" {
    statement = "A view scenario without a `given` step and without the mark still fails with `EM301`."
    origin    = "source"
    cites     = source.rfc_0007
  }
}

dp "empty_history_mark" {
  alias          = "RFC 0007 DPA2"
  controls       = [fr.empty_view_history]
  responsibility = "The `empty_history` scenario attribute and the start rule of a view scenario: one or more `given` steps, or zero `given` steps with `empty_history = true`. An explicit mark replaces the minimum count of `given` steps. A view scenario without a `given` step and without the mark is `EM301`. A `given` step together with the mark is `EM301`. `empty_history` on another scenario is `EM304`, and it does not select a form."
  why            = "The start rule has one owner. The `state_view` production and the view form fix the targets and the `when` and `then` counts, but not the count of `given` steps."
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0007, source.spec]
}

influence {
  from             = [dp.empty_history_mark]
  to               = fr.empty_view_history
  effect           = "material"
  mechanism        = "An explicit mark replaces the minimum count of `given` steps."
  mechanism_source = "source"
  cites            = source.rfc_0007
}

# FRA2 and FRA3 are descendants of the pattern grammar (DP7 > DP7.3). These
# two effects are the parent and child link of the source. Inside DP7.3, the
# keyword and the form are fixed, and the level 3 cells below apply.
influence {
  from             = [dp.pattern_grammar]
  to               = fr.empty_view_history
  effect           = "material"
  mechanism        = "The workflow keyword and the form of the scenario decide whether the scenario is a view scenario."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP7 column"
  cites            = source.rfc_0007
}

influence {
  from             = [dp.pattern_grammar]
  to               = fr.dispatch_assertions
  effect           = "material"
  mechanism        = "The workflow keyword and the form of the scenario decide whether a `then` command step is legal."
  mechanism_source = "source"
  source           = "Section 6.4, second table, DP7 column"
  cites            = source.rfc_0007
}

decision "empty_view_start" {
  addresses   = [fr.empty_view_history]
  selected    = "explicit_mark"
  provisional = true
  why         = "An explicit mark keeps the v0.7.0 detection of a forgotten `given` step. Measurement M2: in real models, count view scenarios that lack a `given` step by mistake, and view scenarios that need an empty start."
  cites       = source.rfc_0007

  candidate "explicit_mark" {
    dps = [dp.empty_history_mark]
    information { basis = "unknown" }
  }

  candidate "unmarked_zero_given" {
    dps = [dp.unmarked_zero_given]
    information { basis = "unknown" }
  }
}

dp "unmarked_zero_given" {
  controls       = [fr.empty_view_history]
  responsibility = "View scenarios accept zero `given` steps without a mark."
  decision       = "rejected"
  why            = "A forgotten `given` step then passes. The validator loses a v0.7.0 detection."
  origin         = "source"
  cites          = source.rfc_0007
}

fr "dispatch_assertions" {
  alias      = "RFC 0007 FRA3"
  parent     = dp.scenario_tables
  need       = need.typed_behavior_scenarios
  statement  = "An action form scenario with a processor can state that the processor issues a named command, or that it does not issue it."
  bounded_by = [constraint.additive_v080, constraint.v070_controls_stay]
  origin     = "source"
  cites      = source.rfc_0007

  criterion "dispatch_stated" {
    statement = "A `then` command step states dispatch. `expect_no_dispatch = true` on that step states no dispatch. Contradictory steps are `EM305`."
    origin    = "source"
    cites     = [source.rfc_0007, source.spec]
  }

  criterion "no_edge_required" {
    statement = "Neither assertion requires a matching flow edge."
    origin    = "source"
    cites     = source.rfc_0007
  }
}

dp "dispatch_steps" {
  alias          = "RFC 0007 DPA3"
  controls       = [fr.dispatch_assertions]
  responsibility = "A `then` command target in an automation action form scenario whose `when` step targets a processor, and the step attribute `expect_no_dispatch`. Each step keeps exactly one target. No scenario rule reads edges. `expect_no_dispatch` on another step is `EM304`. Contradictory steps are `EM305`."
  why            = "The `then` command step has one owner. The action form fixes the `when` step and the event and error targets of `then` steps, but not the command target."
  decision       = "selected"
  origin         = "source"
  cites          = [source.rfc_0007, source.spec]
}

influence {
  from             = [dp.dispatch_steps]
  to               = fr.dispatch_assertions
  effect           = "material"
  mechanism        = "A `then` command step states dispatch, and `expect_no_dispatch` states no dispatch. Each step keeps exactly one target."
  mechanism_source = "source"
  cites            = source.rfc_0007
}

# DPA2 and DPA3 are descendants of the pattern grammar (DP7 > DP7.3). This
# effect on FR7 is the "parent and child link" of the source, not a coupling
# between siblings.
influence {
  from             = [dp.empty_history_mark, dp.dispatch_steps]
  to               = fr.pattern_behavior
  effect           = "material"
  mechanism        = "These controls extend the scenario table of the v0.7.0 pattern grammar. They change the result only for scenarios that use them. Each v0.7.0 scenario keeps its result."
  mechanism_source = "source"
  source           = "Section 6.4, first table, FR7 row"
  cites            = source.rfc_0007
}

decision "dispatch_form" {
  addresses   = [fr.dispatch_assertions]
  selected    = "command_steps"
  provisional = true
  why         = "A command step states dispatch for each command. A report outside core validity compares positive assertions with processor edges. A negative assertion without an edge is not a disagreement."
  cites       = source.rfc_0007

  candidate "command_steps" {
    dps = [dp.dispatch_steps]
    information { basis = "unknown" }
  }

  candidate "scenario_flag" {
    dps = [dp.no_dispatch_scenario_flag]
    information { basis = "unknown" }
  }

  candidate "invented_outcome" {
    dps = [dp.invented_no_dispatch_outcome]
    information { basis = "unknown" }
  }

  candidate "edge_required" {
    dps = [dp.dispatch_requires_edge]
    information { basis = "unknown" }
  }
}

dp "no_dispatch_scenario_flag" {
  controls       = [fr.dispatch_assertions]
  responsibility = "A scenario-level flag that states that the processor issued nothing."
  decision       = "rejected"
  why            = "It needs a step with no target, against the one-target rule (`EM302`). The command step states the same fact for each command."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "invented_no_dispatch_outcome" {
  controls       = [fr.dispatch_assertions]
  responsibility = "An invented error, event, or empty list states that no dispatch occurs."
  decision       = "rejected"
  why            = "The gap report shows that each of these states a different fact."
  origin         = "source"
  cites          = source.rfc_0007
}

dp "dispatch_requires_edge" {
  controls       = [fr.dispatch_assertions]
  responsibility = "A dispatch assertion requires the command in the `to` list of the processor."
  decision       = "rejected"
  why            = "Rejected for core validation. It breaks constraint C5, because scenario rules then read edges. Negative assertions can name commands without an edge."
  origin         = "source"
  cites          = source.rfc_0007
}

# Cells between the productions and the RFC 0007 extensions (FRA2, FRA3).
# The design order is the four productions, then `empty_history_mark`, then
# `dispatch_steps`. `dispatch_steps` must follow `action_form`.

influence {
  from             = [dp.action_form]
  to               = fr.dispatch_assertions
  effect           = "material"
  mechanism        = "A dispatch assertion is legal only in an action form scenario with exactly one `when` step that targets a processor. The action form admits that `when` step."
  mechanism_source = "inferred"
  source           = "Specification, section Dispatch Assertions"
  under            = context.accepted_edits
  cites            = [source.spec, source.rfc_0007]
}

influence {
  from    = [dp.state_change_production, dp.state_view_production, dp.view_form]
  to      = fr.dispatch_assertions
  effect  = "none"
  because = "A dispatch assertion concerns an action form scenario only. The workflow keyword and the count of `when` steps select the production and the form, and these productions fix no rule of an action form scenario."
  source  = "Specification, sections Scenarios and Dispatch Assertions"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = [source.spec, source.rfc_0005]
}

influence {
  from    = [dp.state_change_production, dp.state_view_production, dp.action_form, dp.view_form]
  to      = fr.empty_view_history
  effect  = "none"
  because = "The start rule alone owns the count of `given` steps of a view scenario. The productions fix the targets and the `when` and `then` counts. `empty_history` does not select a form."
  source  = "Specification, section Scenario Attributes"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.empty_history_mark, dp.dispatch_steps]
  to      = fr.state_change_scenarios
  effect  = "none"
  because = "The `state_change` production fixes its own targets and counts. `empty_history` and `expect_no_dispatch` do not fit a `state_change` scenario (`EM304`), and the dispatch rule applies only to an action form scenario."
  source  = "Specification, sections Scenario Attributes and Dispatch Assertions"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.empty_history_mark]
  to      = fr.state_view_scenarios
  effect  = "none"
  because = "The start rule owns the count of `given` steps. The mark changes no step target and no `when` or `then` count."
  source  = "Specification, section Scenario Attributes"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.empty_history_mark]
  to      = fr.automation_view_scenarios
  effect  = "none"
  because = "The start rule owns the count of `given` steps. The mark changes no step target and no `when` or `then` count."
  source  = "Specification, section Scenario Attributes"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.dispatch_steps]
  to      = fr.state_view_scenarios
  effect  = "none"
  because = "The dispatch rule applies only to an action form scenario. The `state_view` production fixes its own `then` targets."
  source  = "Specification, section Dispatch Assertions"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.dispatch_steps]
  to      = fr.automation_view_scenarios
  effect  = "none"
  because = "The dispatch rule applies only to an action form scenario. The view form fixes its own `then` targets."
  source  = "Specification, section Dispatch Assertions"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.empty_history_mark]
  to      = fr.automation_action_scenarios
  effect  = "none"
  because = "`empty_history` on an action form scenario is `EM304`, and it does not select a form. The mark changes no target or count of the action form."
  source  = "Specification, section Scenario Attributes"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

influence {
  from    = [dp.dispatch_steps]
  to      = fr.automation_action_scenarios
  effect  = "none"
  because = "The action form fixes the `when` step and the event and error targets of `then` steps. The dispatch rule owns only the command target, and it adds or removes no step."
  source  = "Specification, section Dispatch Assertions"
  under   = context.accepted_edits
  origin  = "inferred"
  cites   = source.spec
}

# ---------------------------------------------------------------------------
# Decisions of RFC 0005 and RFC 0006
# ---------------------------------------------------------------------------

decision "automation_list_scenarios" {
  addresses   = [fr.automation_view_scenarios]
  selected    = "absent_when"
  provisional = true
  why         = "A view form that the absence of `when` selects meets both criteria with the existing block and the existing `state_view` shape. Residual risk: an author forgets the `when` step in an action form scenario. The validator then reads a view form and reports `EM303` on the `then` event instead of `EM301`. The diagnostic detail must name both forms. Test this case with authors."
  cites       = source.rfc_0005

  candidate "absent_when" {
    dps = [dp.view_form]
    information { basis = "unknown" }
  }

  candidate "comment_only" {
    dps = [dp.list_rule_in_comment]
    information { basis = "unknown" }
  }

  candidate "action_then_readmodel" {
    dps = [dp.action_then_readmodel]
    information { basis = "unknown" }
  }

  candidate "separate_state_view" {
    dps = [dp.separate_state_view_list]
    information { basis = "unknown" }
  }

  candidate "view_scenario_block" {
    dps = [dp.view_scenario_block_kind]
    information { basis = "unknown" }
  }
}

dp "list_rule_in_comment" {
  controls       = [fr.automation_view_scenarios]
  responsibility = "Keep v0.5.0 and write the closing rule of the list in a scenario `comment`."
  decision       = "rejected"
  why            = "It meets FR1 but fails the FR2 criterion, because no tool reads a comment."
  origin         = "source"
  cites          = source.rfc_0005
}

dp "action_then_readmodel" {
  controls       = [fr.automation_action_scenarios, fr.automation_view_scenarios]
  responsibility = "Allow `then { readmodel }` in an action form scenario."
  decision       = "rejected"
  why            = "One scenario then asserts an action and a projection together. FR1 and FR2 share one control, which couples them."
  origin         = "source"
  cites          = source.rfc_0005
}

dp "separate_state_view_list" {
  controls       = [fr.automation_view_scenarios]
  responsibility = "Model the to-do list again in a separate `state_view`."
  decision       = "rejected"
  why            = "The read model gets two owners with two questions to keep equal. The automation still reads its own copy."
  origin         = "source"
  cites          = source.rfc_0005
}

dp "view_scenario_block_kind" {
  controls       = [fr.automation_view_scenarios]
  responsibility = "A new `view_scenario` block kind."
  decision       = "rejected"
  why            = "It meets both criteria, but it adds a keyword for a shape that `scenario` already has in `state_view`."
  bounded_by     = [constraint.no_new_keyword]
  origin         = "source"
  cites          = source.rfc_0005
}

decision "issuer_signal" {
  addresses   = [fr.missing_issuer_report]
  selected    = "incoming_edge_rule"
  provisional = true
  why         = "`EM404` reads incoming edges and `external_trigger` only. A command whose only reason is `api_endpoint` gets a warning in `valid` and an error in `strict`."
  cites       = [source.rfc_0006, source.spec]

  candidate "incoming_edge_rule" {
    dps = [dp.issuer_signal_rule]
    information { basis = "unknown" }
  }

  candidate "keep_v060" {
    dps = [dp.endpoint_as_issuer_reason]
    information { basis = "unknown" }
  }
}

dp "endpoint_as_issuer_reason" {
  controls       = [fr.missing_issuer_report]
  responsibility = "Keep v0.6.0: `EM404` accepts `api_endpoint` on a command as its reason."
  decision       = "rejected"
  why            = "It fails FR1 and FR2 for a command with only `api_endpoint`. FR5 cannot report the gap."
  origin         = "source"
  cites          = source.rfc_0006
}

decision "issuer_actor_place" {
  addresses   = [fr.issuer_actor]
  selected    = "screen_actor"
  provisional = true
  why         = "The actor stays on the issuer element. RFC 0006 leaves open whether a `processor` can name an actor."
  cites       = source.rfc_0006

  candidate "screen_actor" {
    dps = [dp.screen_actor]
    information { basis = "unknown" }
  }

  candidate "command_actor" {
    dps = [dp.command_actor]
    information { basis = "unknown" }
  }
}

dp "command_actor" {
  controls       = [fr.issuer_actor]
  responsibility = "Add `actor` to `command`."
  decision       = "rejected"
  why            = "It meets FR2, but FR2 then gets two controls that can disagree. FR1 stays unmet."
  origin         = "source"
  cites          = source.rfc_0006
}

decision "interface_form_control" {
  addresses   = [fr.interface_form]
  selected    = "screen_kind"
  provisional = true
  why         = "`kind` on `screen` meets FR1 to FR5 inside the constraints. Residual risks: an author can model a webhook as an API screen, the kind does not survive a round trip through JSON, and the word `kind` also names the block kind. Test these risks with authors. RFC 0006 leaves open whether `interface` or `channel` is a better name."
  cites       = source.rfc_0006

  candidate "screen_kind" {
    dps = [dp.screen_kind]
    information { basis = "unknown" }
  }

  candidate "endpoint_element" {
    dps = [dp.endpoint_element]
    information { basis = "unknown" }
  }

  candidate "endpoint_element_renamed_screen" {
    dps = [dp.endpoint_element_renamed_screen]
    information { basis = "unknown" }
  }

  candidate "type_attribute" {
    dps = [dp.screen_type_attribute]
    information { basis = "unknown" }
  }
}

dp "endpoint_element" {
  controls       = [fr.interface_form]
  responsibility = "A new `endpoint` element."
  decision       = "rejected"
  why            = "It meets FR3, but each issuer rule (`EM201`, `EM401`, `actor`) exists twice. The JSON schema has no type for it, and it adds a keyword."
  bounded_by     = [constraint.no_new_keyword, constraint.json_schema_unchanged]
  origin         = "source"
  cites          = source.rfc_0006
}

dp "endpoint_element_renamed_screen" {
  controls       = [fr.interface_form]
  responsibility = "A new element, and a rename of `screen`."
  decision       = "rejected"
  why            = "It has the costs of the new element. The rename changes no entry of the matrix and breaks every model."
  bounded_by     = [constraint.no_new_keyword, constraint.json_schema_unchanged]
  origin         = "source"
  cites          = source.rfc_0006
}

dp "screen_type_attribute" {
  controls       = [fr.interface_form]
  responsibility = "Name the screen attribute `type`."
  decision       = "rejected"
  why            = "`type` already means the type of a `field`, a `subfield`, and a `field_type`."
  origin         = "source"
  cites          = source.rfc_0006
}
