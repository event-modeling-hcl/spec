# RFC 0005: View Scenarios in Automations

## Status

Accepted for v0.6.0. This RFC describes an additive revision of `.em.hcl`.
The normative rules are merged into the v0.6.0 specification. "Current" in this
RFC means v0.5.0. A v0.5.0 implementation rejects a `then { readmodel = ... }`
step in an `automation` scenario with `EM303`, and an automation scenario
without a `when` step with `EM301`.

## 1. Summary and Motivation

An automation usually has a to-do read model. A to-do read model is a list of
pending work that the processor reads. An event adds a row to the list. A
completion event removes the row. The Event Modeling method specifies this list
with view scenarios: given these events, the list contains these rows, or the
list is empty.

Specification v0.5.0 cannot express these scenarios. Only a `state_view`
scenario can end in a read model. An `automation` scenario needs exactly one
`when` step, and its `then` steps can target only an event or an error. An
author can put the to-do list in a `given` step, but cannot state what the list
contains. The closing rule ("after the completion event, the row leaves the
list") can live only in a `comment`, and no tool can read it.

Add a second scenario form to `automation`: the view form. It has the same
shape as a `state_view` scenario. The `then` read model must belong to the same
automation.

## 2. Proposed Normative Language Changes

An `automation` scenario has one of two forms. The presence of a `when` step
selects the form:

- An action form scenario has exactly one `when` step. Its rules do not change.
- A view form scenario has no `when` step. It has one or more `given` event
  steps and one or more `then` steps. Each `then` step targets a read model of
  the same automation, or an error.

The Scenarios section replaces `automation_scenario` with these productions:

```text
automation_scenario   = action_scenario | view_scenario
action_scenario       = 'scenario' id '{' { au_given | au_when | au_then | comment | attribute } '}'
  (* zero or more au_given, exactly one au_when, one or more au_then *)
view_scenario         = 'scenario' id '{' { av_given | av_then | comment | attribute } '}'
  (* one or more av_given, no when step, one or more av_then *)
au_given              = 'given' '{' ( event_target | readmodel_target ) step_body '}'
au_when               = 'when'  '{' ( processor_target | command_target ) step_body '}'
au_then               = 'then'  '{' ( event_target | error_target ) step_body '}'
av_given              = 'given' '{' event_target step_body '}'
av_then               = 'then'  '{' ( readmodel_target | error_target ) step_body '}'
  (* the read model of av_then belongs to the same automation *)
```

The table row for automation becomes two rows:

| Workflow | Given | When | Then | Cardinality |
| --- | --- | --- | --- | --- |
| automation, action form | event or readmodel | processor or command | event or error | exactly one `when`, one or more `then` |
| automation, view form | event | none | readmodel or error | one or more `given`, zero `when`, one or more `then` |

A view form scenario states the content of a read model after the given events.
It does not run the processor and does not issue a command. `expect_empty_list`
on a view form `then` step states that the list is empty, with the same meaning
as in a `state_view` scenario.

## 3. Compatibility and Migration

This proposal is additive. Every v0.5.0 model stays valid and keeps its meaning,
because every valid v0.5.0 automation scenario has exactly one `when` step and
is an action form scenario.

An implementation of v0.5.0 rejects a view form scenario with `EM301` and
`EM303`. Authors need an implementation of the future specification revision
before they write one. No migration is necessary.

Authors can replace a closing-rule `comment` with a view form scenario. Tools
must not do this automatically, because a comment is prose.

## 4. Validation, Formatter, and Typed-IR Impact

### Validation

The validator selects the form by the count of `when` steps:

1. If the count is 1, apply the current action form rules.
2. If the count is 0, apply the view form rules. Report a missing `given` with
   `EM301`. Report a `then` target that is not a read model or an error with
   `EM303`.
3. If the count is 2 or more, report `EM301`, as today.

A `then` read model that belongs to another workflow is a reference error under
the existing local-reference rules. Do not allocate a new diagnostic code.

Profile severity does not change. The shelf signal (`EM405`) counts view form
scenarios like other scenarios.

### Formatter

No change. Scenario steps keep their source order.

### Typed IR and Consumers

The scenario record already stores typed steps, so the IR needs no new field. A
consumer that must tell the two forms apart reads whether the scenario has a
`when` step.

### Interchange

`scenarioAllows` in `internal/interchange/import_policy.go` copies the scenario
rules of the validator. Change rule 11 of the implementation architecture guide
applies: the same change must update that copy. Import then keeps a JSON
automation specification that ends in a read model, instead of dropping it with
a warning. Export writes a view form scenario as a specification without a
`when` step.

### Agent Skill

The implementation ships an agent skill that copies the scenario productions.
Change rule 20 of the implementation architecture guide applies: the same change
must update that copy and the to-do list guidance in its methodology reference.

Implementation acceptance requires matching validator, interchange, skill,
example, and regression-test changes. These changes are outside this
specification-only proposal.

## 5. Examples and Acceptance Tests

The following snippet shows the proposal. It is not a current v0.5.0 example,
and the current CLI rejects it.

```hcl
automation "request_order_confirmation" {
  readmodel "orders_needing_confirmation" {
    question = "Which placed orders still need confirmation?"
    from     = [event.orders.order_placed, event.notifications.order_confirmation_requested]
    to       = [processor.confirmation_processor]
  }

  processor "confirmation_processor" {
    to = [command.request_confirmation]
  }

  command "request_confirmation" {
    to = [event.notifications.order_confirmation_requested]
  }

  scenario "confirmation_is_requested" {
    given { readmodel = readmodel.orders_needing_confirmation }
    when  { processor = processor.confirmation_processor }
    then  { event = event.notifications.order_confirmation_requested }
  }

  scenario "placed_order_waits_for_confirmation" {
    given { event = event.orders.order_placed }
    then  { readmodel = readmodel.orders_needing_confirmation }
  }

  scenario "confirmed_order_leaves_the_list" {
    given { event = event.orders.order_placed }
    given { event = event.notifications.order_confirmation_requested }
    then {
      expect_empty_list = true
      readmodel         = readmodel.orders_needing_confirmation
    }
  }
}
```

| Source condition | Required result |
| --- | --- |
| Automation scenario with one `when` step | Current action form rules. No change. |
| No `when`, given events, then a local read model | Valid view form scenario. |
| No `when`, given events, then an error | Valid view form scenario. |
| No `when`, no `given` | `EM301`. |
| No `when`, a `given` read model step | `EM303`. A view form given is an event. |
| No `when`, then an event | `EM303`. A view form then is a read model or an error. |
| No `when`, then a read model of another workflow | Reference error under the existing rules. |
| Two `when` steps | `EM301`, as today. |
| Action form, then a read model | `EM303`, as today. |
| Every valid v0.5.0 model | Still valid, with the same diagnostics. |
| Import of a JSON automation specification that ends in a read model | Kept as a view form scenario, with no warning. |
| Export, then import, then a second export | Stable round trip for a model with a view form scenario. |

## 6. Alternatives and Axiomatic Design Analysis

### Needs, Requirements, and Controls

This analysis covers the automation scenario branch, not the whole language.
The criteria are design targets, not measured results.

| Need | Functional requirement and acceptance criterion | Design parameter |
| --- | --- | --- |
| N1: Specify what an automation does | FR1: State which event or error follows when the processor or the command acts. The validator makes sure that the targets are legal. | DP1: The action form scenario |
| N2: Specify the content of a to-do list | FR2: State which rows the list holds after given events, including an empty list. The validator makes sure that the targets are legal. | DP2: The view form scenario |

Constraints: every v0.5.0 model stays valid, the language gets no new block
kind or keyword, and the read model stays inside its automation.

### Independence Axiom

| Functional requirement | DP1: Action form | DP2: View form |
| --- | --- | --- |
| FR1: Specify the action | X | 0 |
| FR2: Specify the list content | 0 | X |

The mapping is uncoupled. A view form scenario never runs the processor, so it
cannot change what an action form scenario asserts. An action form scenario
never ends in a read model, so it cannot change what the list contains. The
count of `when` steps selects the form. One scenario cannot belong to both
forms.

Cross-boundary effects: the validator owns acceptance, the interchange copy must
follow it (change rule 11), and the skill copy must follow it (change rule 20).
These are the existing copies, not new owners.

### Alternatives

| Alternative | Assessment against the same requirements |
| --- | --- |
| Keep v0.5.0 and write the closing rule in a `comment` | Meets FR1. Fails the FR2 criterion, because no tool reads a comment. The skill uses this today. |
| Allow `then { readmodel }` in an action form scenario | Rejected. One scenario then asserts an action and a projection together. FR1 and FR2 share one control, which couples them. |
| Model the to-do list again in a separate `state_view` | Rejected. The read model gets two owners with two questions to keep equal. The automation still reads its own copy. |
| Add a new `view_scenario` block kind | Meets both criteria, but adds a keyword for a shape that `scenario` already has in `state_view`. |
| View form selected by the absence of `when` | Recommended. Meets both criteria with the existing block and the existing `state_view` shape. |

### Information Axiom and Evidence Limits

There are no measured success probabilities for these alternatives. Do not
assign a numerical information score. The recommendation is provisional.

The main residual risk is that an author forgets the `when` step in an action
form scenario. The validator then reads the scenario as a view form, and it
reports `EM303` on the `then` event instead of `EM301`. The diagnostic detail
must name both forms, so that the author sees the cause. Test this case with
authors before acceptance.
