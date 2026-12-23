# RFC 0011: Error Kinds

## Status

Accepted for v0.9.0.

[gklijs](https://github.com/gklijs), who maintains
[SkilJ](https://github.com/gklijs/SkilJ), proposed this attribute in
[issue 1](https://github.com/event-modeling-hcl/spec/issues/1). This RFC keeps
the proposed name, value, and codes. It answers the two open questions of the
issue in sections 4 and 6.

## 1. Summary and Motivation

An error step holds one string, the reason that a person reads:

```hcl
then {
  error = "The withdrawal exceeds the balance."
}
```

Software usually also needs a stable name for the refusal. An API client reacts
to the name, a test asserts it, and generated code returns it. The name must
stay the same when an author improves or translates the reason.

v0.8.1 has no place for the name. SkilJ uses a prefix in the text:
`"insufficient_funds: The withdrawal exceeds the balance."`. The domain expert
then reads a machine label in the diagram, and no rule checks the label.

This RFC adds the optional step attribute `error_kind`:

```hcl
then {
  error      = "The withdrawal exceeds the balance."
  error_kind = "insufficient_funds"
}
```

## 2. Normative Language Changes

`error_kind` is an optional attribute of a scenario step whose target is
`error`. It names the refusal that the step states. The following rules apply:

1. The value is a string with the spelling of a label: lower snake case.
   Another string is `EM003`, also the empty string. A value that is not a
   string is `EM007`.
2. The list of values is open. The language defines no value. When `error_kind`
   is omitted, the kind is absent. No tool derives it from the text, from the
   scenario ID, or from `case`.
3. The attribute is allowed in each scenario form that allows the target
   `error`. On a step with another legal target, it is `EM304`.
4. On a step that already has `EM302` or `EM303`, for example a `given` step
   with `error`, the attribute adds no `EM304`.
5. Equal values in the scenarios of one workflow name the same refusal, also
   when the texts differ. The language gives no meaning to equal values in
   different workflows.
6. The validator does not compare the value with the text, with `case`, with
   another step, or with a lifecycle. The attribute changes no step rule and
   adds no judgment signal.

`error` stays required on an error step, because it is the target of the step.
An `invalid_transition` does not get the attribute (see section 6).

`case` and `error_kind` state different facts. `case` states which kind of
business rule a scenario covers, from a closed list. `error_kind` states which
refusal occurs, in a word of the business.

## 3. Compatibility and Migration

This change is additive. In v0.8.1, `error_kind` is an unsupported attribute
(`EM000`), so no valid v0.8.1 model contains it. Every valid v0.8.1 model stays
valid, keeps its meaning, and keeps its diagnostics. No migration is necessary.

An author can move a prefix from the text into `error_kind`. A tool must not do
this automatically, because a colon in a sentence does not prove a prefix.

An implementation of v0.8.1 rejects the attribute. Do not write it until the
implementation supports v0.9.0.

## 4. Validation, Formatter, and Typed-IR Impact

### Validation

The step schema gets one attribute. No new code is necessary:

| Code | New condition |
| --- | --- |
| `EM003` | The value of `error_kind` is not lower snake case. |
| `EM304` | `error_kind` is on a step whose legal target is not `error`. |

`EM007` for a value of the wrong kind applies as before.

### Formatter

`error_kind` comes directly after `error`. The formatter never adds, removes, or
rewrites it. A v0.8.1 file keeps the same output.

### Typed IR

A scenario step gets the key `error_kind` with the value as written. The key is
omitted when the attribute is omitted. It has no effective value. This differs
from `screen_kind`, `hotspot_kind`, and `decision_kind`.

### Interchange (Not Normative)

The specification does not define JSON conversion, and the Eventmodelers JSON
schema has no field for the kind. The implementation repository decides what
`emhcl export` does. This RFC recommends the existing policy for `case`: write a
warning, and do not export the value.

Do not write the kind as a step tag. A tag is presentation data. An export tag
looks the same as a tag of an author, and a later import cannot separate the
two. The prefix convention then moves from the text to the tag.

This has a consequence for SkilJ, which reads the output of `emhcl export`: the
language change alone does not deliver the kind to it. The typed IR holds the
kind, but the CLI has no command that writes the IR. A command that writes the
IR as JSON solves this for `error_kind`, and also for `case` and lifecycles,
which the export omits. That command is a separate change of the implementation.

## 5. Examples and Acceptance Tests

[`examples/error-kinds.em.hcl`](../examples/error-kinds.em.hcl) is a complete
model with two refusals of one command.

| Case | Expected |
| --- | --- |
| `error_kind = "insufficient_funds"` on a `then` step with `error` | Valid. The IR step has `error_kind`. |
| The same step with another text | Valid. The kind stays the same. |
| An error step without `error_kind` | Valid, without a diagnostic. The IR has no key. |
| An error step with `error_kind` in a `state_view` scenario, or in a scenario of an `automation` in either form | Valid |
| `error_kind = "Insufficient Funds"`, or `error_kind = ""` | `EM003` |
| `error_kind = true` | `EM007` |
| `error_kind` on a `given` event step, a `when` command step, or a `then` event step | `EM304` |
| `error_kind` on a legal `then` command step | `EM304` |
| `error` and `error_kind` on a `given` step | `EM303` only |
| `error_kind` on a step without a target | `EM302` only |
| Two error steps with equal kinds and different texts | Valid, without a diagnostic |
| `error_kind` on an `invalid_transition` | `EM000` |
| Format twice | Identical second output, with `error_kind` directly after `error` |

## 6. Alternatives and Unresolved Questions

| Alternative | Verdict |
| --- | --- |
| Keep the prefix in the text. | Rejected. One value then controls the name and the wording, and no rule checks the name. |
| Use the scenario ID as the name. | Rejected. It names an example. Two scenarios can show one refusal, and one scenario can have several error steps. |
| Declare each refusal in a block, and refer to it from the step. | Rejected for now. It finds a misspelled name, but each refusal needs a declaration and an owner, and `error` gets a second value form. A later revision can add it. |
| A closed list of kinds. | Rejected. Refusals are words of the business, so the language cannot list them. |
| The attribute name `kind`. | Rejected. The IR uses `kind` for the block kind of a step. |
| `error_kind` also on an `invalid_transition`. | Rejected. See below. |

### Why a Lifecycle Does Not Get the Attribute

The issue asks if an `invalid_transition` can have the attribute too, so that a
lifecycle and a scenario name the same refusal. An invalid transition already
has a stable name: its ID, for example
`invalid_transition.booking.confirm_canceled_booking`. A code generator that
reads a lifecycle can use this ID.

Two equal strings would state a link that no rule checks. A rename in one place
breaks the link without a diagnostic. In this language, a link between two parts
is a reference with an exact lookup. If a link is necessary, it needs its own
proposal, for example a reference from the error step to the invalid transition.

### Known Risks

1. A misspelled kind in one of two scenarios gets no diagnostic. To measure
   this, count the refusals that occur in several scenarios, and the kinds that
   differ by mistake. Frequent mistakes are a reason to declare refusals.
2. On a screen, a hotspot, an evidence source, and a decision, `kind` has a
   closed list. `error_kind` has an open list. The specification must say so.

There are no unresolved questions about the rule. The choice of an export for
the kind stays open in the implementation repository.

## 7. Axiomatic Design Impact

The branch is [`design/18-error-kind.ad.hcl`](../design/18-error-kind.ad.hcl).

| Fact in `design/` | Role |
| --- | --- |
| `need.stable_refusal_name` | The need of the issue |
| `fr.refusal_name` | FR1: an error step can state which refusal it is, apart from the reason text |
| `dp.error_kind` | DP1: the step attribute with its rules |
| `decision.refusal_name_form` | The selected form and the six rejected alternatives of section 6 |
| `constraint.additive_v090` | The compatibility rule of section 3 |

The pair is a sibling of `fr.scenario_case`, not a child of the scenario table.
Like a case, a name adds no step target and changes no step count.

The material cells of the new pair are:

| Requirement | Control | Reason |
| --- | --- | --- |
| `fr.refusal_name` | `dp.error_kind` | The attribute holds the name in its own place. |
| `fr.refusal_name` | `dp.qualified_namespace` | The value uses the spelling rule of a label. |
| `fr.refusal_name` | `dp.pattern_grammar` | The scenario table decides which steps can have the target `error`. |
| `fr.determinism` | `dp.error_kind` | The attribute needs a place in the formatter order. |
| `fr.problem_reports` | `dp.error_kind` | The closed schema and two codes change. |
| `fr.tool_model` | `dp.error_kind` | The IR of a step needs a field. |

Every other cell is zero, with its reason in the file. The level 1 mapping stays
decoupled. In the design order, the namespace and the pattern grammar come
before `dp.error_kind`. The formatter order, the diagnostics, and the IR shape
come after it.

The design model also changes in these places:

- The criterion `facts_readable_from_ir` of `fr.tool_model` gets the error kind,
  because this requirement alone says what the IR holds.
- `module.pattern_rules` realizes `dp.error_kind`.
- Three scenarios in `design/50-scenarios.ad.hcl` translate section 5.
