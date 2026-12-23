# RFC 0003: Hotspot Resolution

## Status

Proposed. Not part of Specification v0.10.0. This revision depends on the
`decision` record in Part C of [RFC 0007](0007-method-facts.md), which v0.8.0
defines.
The current implementation accepts hotspot `status`, but does not accept
`resolution`.

## 1. Summary and Motivation

Hotspots already support `status = "open"` and `status = "resolved"`.
Omission means open. Status states whether a question still needs attention.
It does not record the answer.

Add an optional `resolution` reference to a `decision` record.
The decision owns the answer in `statement` and its explanation in `reason`.
The hotspot owns the question, its status, and the reference to that decision.
Do not copy the answer into a second hotspot attribute.

This proposal records the latest linked answer, not a complete decision history.
Reopening preserves that link and the answer while the question is reviewed.
Status remains the sole authority for whether the hotspot is open.

## 2. Proposed Normative Language Changes

A `hotspot` retains its required `question` and existing optional `description`,
`on`, and `status` attributes. It gains optional `resolution`.
The following rules apply:

1. `status` is a literal string: `"open"` or `"resolved"`. Omission means open.
2. `resolution` is a traversal in the exact form `decision.<id>`.
   It names a top-level decision as defined by RFC 0007, Part C.
   A string or another reference form is `EM101`. An unknown decision is `EM102`.
3. `resolution` is optional for both statuses. It never supplies or changes status.
   A resolved hotspot without a resolution remains valid.
4. An open hotspot can retain a resolution. Consumers must show that the
   linked decision is the previous answer under review, not proof of closure.
5. Reopening changes `status` to `"open"`. It does not require deleting or
   changing `resolution`, the decision, or the hotspot's attachment.
6. `description` remains background or context for the question.
   The linked decision's `statement` owns the answer. Its `reason` owns the
   explanation. None of these values adds executable behavior.
7. Changing a decision's statement or reason does not resolve or reopen a hotspot.
   Changing a resolution link does not change status.
8. A decision does not reference a hotspot through `on`, as RFC 0007 specifies.
   The answer link runs from hotspot to decision, not in both directions.
9. Several hotspots can refer to the same decision when it answers their questions.
   Each hotspot keeps its own status. The language does not compare question
   wording with the decision's statement.

The hotspot ID, question, and attachment survive resolution and reopening.
The language adds no workflow, event, scenario, or flow edge as a side effect.
Consumers must not infer status from the presence, absence, or text of a decision.

## 3. Compatibility and Migration

This is an additive proposal. Every v0.8.0 model remains valid and keeps its
meaning, including a resolved hotspot without an answer.
Existing models need no migration.

A v0.8.0 implementation rejects `resolution` as unknown syntax. An older
implementation also rejects `decision`.
Authors need an implementation of the future revision before using them.
This RFC assigns no release version and changes no current language rule.

Authors can move an answer from a hotspot's `description` into a decision's
`statement` and link it through `resolution`.
They must supply the decision's required `reason`.
Tools must not do this automatically, because prose does not reliably separate
background, answer, and explanation.

The earlier draft proposed a literal answer string in `resolution`.
This revision replaces that proposal with a decision reference.
No accepted language revision needs a string-to-reference compatibility path.

## 4. Validation, Formatter, and Typed-IR Impact

### Validation

Add `resolution` to the hotspot attribute schema and resolve it by exact decision ID.
Use `EM101` for an invalid reference form and `EM102` for a missing decision.
A malformed HCL expression remains subject to the existing parse rules.
The decision's required non-empty `statement` and `reason` follow RFC 0007.

Keep `EM406` controlled only by effective status.
An omitted or open status produces `EM406`, even with a resolution.
A resolved status produces no `EM406`, even without a resolution.
Profile severity stays unchanged.

A broken resolution reference is a core error and prevents the IR.
This does not turn the hotspot into an open or resolved hotspot.
No new diagnostic code is necessary.

### Formatter

Keep the existing relative order of `description`, `status`, `question`, and `on`.
Place `resolution` in the relationships group, directly before `on`.
With RFC 0007, `kind`, `category`, `question`, `options`, and `concerns` remain
in the semantic configuration group.

Preserve the decision traversal and do not write omitted attributes.
The formatter does not copy decision text into the hotspot.
Formatting stays idempotent, which means that a second run changes nothing.

### Typed IR and Consumers

The hotspot IR owns an optional qualified decision ID in `resolution`.
The model's decisions own their statements and reasons, as RFC 0007 specifies.
Absence remains distinct from a linked answer.

Consumers resolve the ID to display the answer and its reason.
They combine this content with the hotspot's effective status.
An open hotspot with a linked decision displays the previous answer under review.

Status alone determines open-hotspot counts and `EM406`.
The link changes no causal edge, workflow status, chapter membership, or event contract.
Formats that cannot retain decisions or their links follow the existing loss-reporting
policy. They must not invent an event or silently replace the link with copied text.

Implementation acceptance requires matching schema, resolver, validator, formatter,
IR, consumer, skill-reference, and regression-test changes.
These changes are outside this specification-only proposal.

## 5. Examples and Acceptance Tests

These examples use proposed syntax from this RFC and RFC 0007.
The current CLI does not support it.
Each snippet shows records, not a complete model.

### Record an answer

The decision stores the answer and its reason.
The hotspot links to it and independently states that the question is resolved.
The decision omits `on`, so its scope is the whole model.

```hcl
decision "reminder_channel" {
  statement = "Send reminders by email. SMS is outside this model."
  reason    = "The clinic agrees to use email for this release."
}

hotspot "notification_channel" {
  description = "Clinic staff need a single agreed channel."
  status      = "resolved"
  question    = "Which channel sends appointment reminders?"
  resolution  = decision.reminder_channel
}
```

### Reopen without losing the previous decision

Keep the `reminder_channel` decision from the first example.
Change the hotspot to the form below.
It receives `EM406` and retains the previous answer under review.

```hcl
hotspot "notification_channel" {
  description = "Reopened because the clinic now requires SMS support."
  status      = "open"
  question    = "Which channel sends appointment reminders?"
  resolution  = decision.reminder_channel
}
```

The acceptance cases cover independent status and answer ownership:

| Source condition | Required result |
| --- | --- |
| No status and no resolution | Valid. Effectively open. `EM406` applies. |
| `status = "resolved"`, no resolution | Valid. No `EM406`. Old models keep their meaning. |
| Resolved hotspot linked to an existing decision | Valid. Display its statement and reason. No `EM406`. |
| Open hotspot linked to an existing decision | Valid. Display the previous answer under review. `EM406` applies. |
| No status, with a valid decision link | Effectively open. The link does not suppress `EM406`. |
| String, list, or wrong reference kind in `resolution` | `EM101` |
| `resolution = decision.missing` | `EM102`, independent of hotspot status |
| Linked decision with blank statement or reason | `EM007` under RFC 0007. The link does not exempt the decision. |
| Any status other than open or resolved | Existing enum error |
| Change only the linked decision's statement or reason | Answer content changes. Hotspot status, attachment, and `EM406` stay unchanged. |
| Replace a resolution link with another existing decision | Display the new answer. Hotspot status and `EM406` stay unchanged. |
| Resolve and reopen the same hotspot | ID, question, attachment, decision link, and decision content survive. |
| Two hotspots link to one decision, and one reopens | The other hotspot keeps its status. Both retain the decision link. |
| Rename or remove a linked decision | `EM102` at each unrepaired reference |
| Format twice and reload | Identical second formatting output. The decision and the link survive. |

Apply the `EM406` cases under every profile: informational in `workshop`, warning
in `valid`, and error in `strict`.
Include an old resolved-without-answer model in compatibility tests.

## 6. Alternatives and Axiomatic Design Analysis

### Needs, Requirements, and Controls

The analysis covers the hotspot answer branch, not the whole language.
The criteria are proposed design targets, not measured user-research results.
The language owner's selected mechanism is one linked decision per hotspot answer.

| Need | Functional requirement and acceptance criterion | Design parameter |
| --- | --- | --- |
| N0: Store each answer once, with its reason | FR0: Answer wording and explanation have one owner. Consumers read them from that owner. | DP0: The identified decision record of RFC 0007, with statement and reason. |
| N1: Identify questions that need attention | FR1: Effective status alone classifies open versus resolved and controls `EM406`. | DP1: Explicit two-value hotspot status, with omission treated as open. |
| N2: Retain the answer through reopening | FR2: Each hotspot can retain a link to its answer in either status. | DP2: An optional exact decision reference in `resolution`, with no status inference. |

Existing models must remain valid. The question stays required.
Source text remains the authority, and the proposal adds no executable behavior
or task-management lifecycle.

### Independence Axiom

The rows are requirements and the columns are controls.
The range includes changes to decision text and identity, hotspot status, and the
resolution link, with the hotspot ID, question, and attachment held fixed.
`X` means a material influence, and `0` means none within that range.

| | DP0: Decision | DP1: Status | DP2: Resolution link |
| --- | --- | --- | --- |
| FR0: One answer owner | X | 0 | 0 |
| FR1: Classify outstanding questions | 0 | X | 0 |
| FR2: Retain a valid answer link | X | 0 | X |

FR2 depends on DP0 because renaming or removing a decision breaks its links.
Changing decision text preserves the links and never changes hotspot status.
The zeros in FR1 require consumers to read status alone.
The zero for FR2 under DP1 requires the link to remain legal in either status.

This mapping is decoupled, not wholly uncoupled.
Establish decision identities first, then link hotspots to them.
Status can change independently. After a decision rename, repair its references.
After an answer edit, consumers display the changed answer without changing status.

Reference resolution is a control junction (C): resolve the decision before display.
Combining status and answer for display is a summation junction (S).
There is no automatic repair loop or inference of closure.
A core error still prevents the whole IR, so local independence does not promise
partial model output after a broken reference.

### Alternatives

The alternatives use the same requirements and compatibility constraint:

| Alternative | Assessment |
| --- | --- |
| Status only | Does not retain a separately identifiable answer. |
| Answer in hotspot description | Does not separate background from the answer. |
| Literal answer text in resolution | Replaced by the selected linked decision. It gives the answer another storage form and no shared decision identity. |
| Optional decision link independent of status | Selected. One decision owns the answer and reason. Reopening retains its link. |
| Decision points back to the hotspot | Rejected. It adds a reverse dependency when the hotspot already owns the answer link. |
| Infer status from the linked answer | Rejected. An answer edit then controls closure and cannot preserve the reopening case. |
| Require an answer before resolved status | Rejected for compatibility. Existing resolved hotspots without answers remain valid. |
| Permit a link only when resolved | Rejected. Reopening forces removal or relocation of the link. |
| Full decision history with authors and dates | Outside scope. Version control retains source history. |

### Information Axiom and Evidence Limits

No measured joint success probabilities exist for these alternatives.
Do not assign a numerical information score or treat fewer fields as lower
information content. The language owner's selection is not empirical proof of reliability.

A reader can mistake the answer linked from an open hotspot for a currently
accepted answer. Display must identify it as the previous answer under review.
A shared decision also means that one answer edit affects every linked hotspot's
displayed answer, although their statuses remain independent.

Compare closed and reopened examples with domain reviewers.
Ask which question still needs attention and which answer was recorded.
Measure correct identification of both outcomes together.
Include a shared decision and a renamed decision to assess the reference risks.

The proposal adds no status values, mandatory answer, automatic closure, or
business-model updates. Acceptance and a release version remain language-governance decisions.

## 7. Axiomatic Design Impact

The model in [`design/`](../design/) already holds this proposal as an
alternative that is not selected. The numbers FR0 to FR2 and DP0 to DP2 are the
numbers of section 6.

| Section 6 | Fact in `design/` | State |
| --- | --- | --- |
| FR0, DP0 | `fr.decision_records`, `dp.decision_record` | Selected in v0.8.0 |
| FR1, DP1 | The criterion `status_controls_signal` of `fr.open_record_kinds`, and the hotspot status in `dp.workshop_record_blocks` | Selected in v0.8.0 |
| FR2, DP2 | `fr.answer_link`, `dp.resolution_reference`, under the control `dp.hotspot_answer_link` | Proposed |
| Alternatives | The candidate `rfc_0003` of `decision.open_record_form` | Not selected |

The proposal changes no requirement that v0.8.0 selects. Its material cells
outside the diagonal are:

| Requirement | Control | Reason |
| --- | --- | --- |
| `fr.answer_link` | `dp.decision_record` | A rename or a removal of a decision breaks its links. |
| `fr.determinism` | `dp.hotspot_answer_link` | `resolution` needs a place in the formatter order. |
| `fr.tool_model` | `dp.hotspot_answer_link` | The IR of a hotspot gets the field `resolution`. The model does not state this cell yet. |
| `fr.problem_reports` | `dp.hotspot_answer_link` | The closed schema needs an entry for `resolution`. The model does not state this cell yet. |

If this RFC is accepted, do these steps in `design/` before the specification
changes:

1. Select the candidate `rfc_0003` in `decision.open_record_form`. Set
   `dp.hotspot_answer_link` and `dp.resolution_reference` to `selected`, and
   `dp.hotspot_attributes` to `superseded`.
2. Add a child requirement and a control for the v0.8.0 hotspot attributes
   under `dp.hotspot_answer_link`. This control then has children, and only a
   leaf control can own the state `hotspot_kinds`.
3. State the 16 cells of `dp.hotspot_answer_link` at level 1 that the model
   does not hold. The cells of `dp.hotspot_attributes` are the starting point.
4. Assign the new leaf controls to `module.workshop_records`, and translate the
   acceptance rows for RFC 0003 in RFC 0007 section 5.2 into scenarios.
5. Add a source for the new specification version, and change the title of
   `source.rfc_0003`.
