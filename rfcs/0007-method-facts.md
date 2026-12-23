# RFC 0007: Method Facts in the Model

## Status

Accepted in v0.8.0 (2026-11-06), all four parts, A to D. The specification
`eventmodeling.hclspec.md` holds the normative text. "Current" in this RFC
means v0.7.0. The rest of this RFC is the record of the proposal. A note of
2026-12-10 in section 6.5 corrects the placement of DPA2 and DPA3 in the
design analysis, and a note of 2026-12-22 limits the class of the whole
mapping. The notes change no language rule.

The RFC has four parts, A to D. Section 6.5 gives the order in which the parts
depend on each other. A v0.7.0 implementation rejects every new construct in
this RFC. Appendix A lists the probes that show this.

## 1. Summary and Motivation

A method skill is an agent instruction that does one step of the Event Modeling
method. The `emhcl-plugin` repository proposes a set of method skills in which
no skill names another skill. The proposal is
`docs/event-modeling-uncoupled-skills.md` in that repository. This RFC calls it
"the skill design".

The skill design puts all shared meaning into one model contract. The skills
then exchange work only through the content of the model. Part 2 of the skill
design lists twelve facts, L1 to L12, that the skills need and that v0.7.0
cannot hold. Today the skills keep these facts in prose, in a scenario
`comment`, or in a separate file next to the model. No tool can read them
there.

This RFC adds ten of these facts to the language and defers two. Each new fact
is optional. No new fact adds a flow edge, a board position, a chapter
membership, or a judgment signal. The v0.7.0 design stays as it is.

| Item | Fact that the skills need | Decision | Part |
| --- | --- | --- | --- |
| L4 | The business case that a scenario covers | Proposed: `case` on `scenario` | A |
| L8 | A view before any event | Proposed: `empty_history` on a view scenario | A |
| L9 | An automation issues a command, or does not issue it | Proposed: a `command` target in an automation `then` step, and `expect_no_dispatch` | A |
| L3 | The identity of a stream | Proposed: `identity` on `aggregate` | B |
| L2 | The lifecycle of a stream | Proposed: a top-level `lifecycle` block | B |
| L5 | The evidence for an element, and its certainty | Proposed: top-level `evidence_source` and `evidence` blocks | C |
| L6 | Decisions and accepted debt | Proposed: a top-level `decision` block | C |
| L7 | Kinds of open records | Proposed: `kind`, `category`, `options`, and `concerns` on `hotspot` | C |
| L1 | The source of a field value | Proposed: a workflow-local `field_source` block | D |
| L10 | Correlation keys and deduplication keys | Proposed: two flags on `field` and `subfield` | D |
| L11 | Role permissions | Deferred (section 2.5) | none |
| L12 | Read model freshness | Deferred (section 2.5) | none |

Two proposals differ from the skill design. The skill design puts the
lifecycle inside `aggregate` and an `evidence` block inside each element. This
RFC uses top-level blocks for both. Section 6.7 gives the reason. The top-level
form keeps the catalog free of references into workflows, and it adds no
`evidence` block to the schema of each element.

### 1.1 Terms

The RFC uses these terms:

- Stream: the history of the events of one aggregate instance.
- Lifecycle: the states of a stream and the moves between them.
- Transition: one move of a stream from one state to another state.
- Scenario case: the kind of business rule that one scenario states.
- Record: a top-level block that describes the model and adds no behavior.
  In v0.7.0, `hotspot` is a record.
- Attach target: the element that a record names in its `on` attribute.
- Field source: a statement that the value of a field comes from other fields.
- Dispatch: the issue of a command by a processor.

### 1.2 Boundary and Constraints

The boundary is the source text, validation, formatting, and the typed IR.
The `emhcl` reports that the skill design asks for, for example `emhcl status`
and `emhcl coverage`, are outside the boundary. Section 4.5 names the IR facts
that they can read.

| ID | Constraint | Source |
| --- | --- | --- |
| C1 | The source syntax is HCL. | ADR 0002 |
| C2 | The revision is additive. Every valid v0.7.0 model stays valid, keeps its meaning, and keeps its set of diagnostic codes and severities. | Specification, Compatibility |
| C3 | The source text is the only authority. The language has no computed values and no formula language. | Specification, Model Files |
| C4 | Concepts are block kinds. Labels are lower snake case. | Specification, Language Principles |
| C5 | The v0.7.0 controls stay: the board alone sets the story order, chapters own membership only, file layout has no meaning, the profile assigns severity only, core validity alone gates the IR, titles are literal, and scenario rules read the workflow keyword and the step target kinds, not the edges. | Specification, Language Principles, RFC 0004 |
| C6 | Reference resolution stays an exact lookup. No new reference form searches for a name. | Specification, References and Identity |
| C7 | The RFC adds no judgment signal. The profile table does not change. | This RFC |

C7 is a choice of scope, not a limit of the method. The skill design asks the
tool for gate reports and coverage counts (items T3, T4, and T10 of the skill
design). With this RFC, a tool computes them from the IR, outside `validate`. A
later RFC can make one of these reports a judgment signal, with evidence of its
value.

## 2. Proposed Normative Language Changes

These rules apply only to the proposed revision. All v0.7.0 rules stay in force
unless a rule below extends them.

### 2.1 Part A: Scenario Facts

#### 2.1.1 Scenario Case (L4)

`case` is an optional attribute of `scenario`. Its value is one string from a
closed list. The list has two groups, and the form of the scenario selects the
group.

| Group | Scenario forms that accept the group |
| --- | --- |
| Command cases | `state_change` scenario, `automation` action form scenario |
| Read model cases | `state_view` scenario, `automation` view form scenario |

The command cases are:

| Value | The scenario states |
| --- | --- |
| `happy_path` | the normal success |
| `variant` | a different success from other valid input |
| `refused_input` | input that the business refuses |
| `state_violation` | a state of the stream in which the command is not valid |
| `business_duplicate` | a repeat of an action on something that is already in that state |
| `limit` | a value a little below or a little above a threshold, a quota, or a deadline |
| `authorization` | a role that must not do the action |
| `alternative_path` | a context that leads to a different valid outcome |
| `external_failure` | another system or a scheduler that does not answer |
| `compensation` | the undo of an action, or the start of its cleanup |

The read model cases are:

| Value | The scenario states |
| --- | --- |
| `appear` | an event that makes an item or a value appear |
| `change` | an event that changes an item or a value |
| `disappear` | an event that removes an item or a value |

These values are the cases of section K5 of the method contract in the skill
design.

Rules:

1. An unknown string is `EM008`. A value that is not a string is `EM007`.
2. A value from the wrong group for the scenario form is `EM304`. For example,
   `case = "appear"` in a `state_change` scenario is `EM304`.
3. When `case` is omitted, the case is absent. The language never infers a case
   from the steps.
4. `case` never changes the step rules. The validator does not compare the case
   with the steps. For example, it does not require an `error` step in a
   `refused_input` scenario.

#### 2.1.2 Empty Starting History (L8)

`empty_history` is an optional Boolean attribute of a `state_view` scenario and
of an `automation` view form scenario.

1. If `empty_history = true`, the scenario states the read model before any
   event. It has no `given` step and one or more `then` steps.
2. If `empty_history = true` and the scenario has a `given` step, the scenario
   is `EM301`.
3. If `empty_history` is `false` or omitted, the v0.7.0 rules apply. A view
   scenario without a `given` step is `EM301`, as today.
4. `empty_history` on a `state_change` scenario or on an `automation` action
   form scenario is `EM304`. These scenarios already accept zero `given` steps.
   On them, the attribute only repeats that fact.
5. The count of `when` steps still selects the form of an `automation`
   scenario. `empty_history` does not select a form.

An empty start uses `empty_history`, not a fourth read model case.
The empty-start examples omit `case`.
A tool can count these scenarios from `empty_history` without inferring a case.

```hcl
scenario "no_booking_yet" {
  empty_history = true

  then {
    expect_empty_list = true
    readmodel         = readmodel.open_bookings
  }
}
```

#### 2.1.3 Dispatch Assertions (L9)

In an `automation` action form scenario whose `when` step targets a processor,
a `then` step can target a command:

```hcl
then {
  command = command.record_deposit
}
```

The step states that the processor issues this command in the given situation.
Field blocks and a `fields` list on the step state the values of the issued
command.

`expect_no_dispatch = true` on such a step states that the processor does not
issue this command in the given situation.

Rules:

1. The command is a command of the same automation, in the local form
   `command.<id>`. A command of another workflow, in the form
   `command.<workflow>.<id>`, is `EM101`.
2. A `then` command step in a scenario whose `when` step targets a command is
   `EM303`, as today.
3. A `then` command step in a `state_change` or `state_view` scenario is
   `EM303`, as today.
4. `expect_no_dispatch` on a step that is not a `then` command step is `EM304`.
   A field block or a `fields` list on an `expect_no_dispatch` step is `EM304`.
5. If two `then` steps of one scenario name the same command, and only one of
   them has `expect_no_dispatch = true`, the scenario is `EM305`.
6. A scenario can have `then` event steps, `then` error steps, and `then`
   command steps together.
7. The validator does not require that the processor `to` list names the
   command. This applies to both dispatch and no-dispatch assertions.
   v0.7.0 scenario rules read the workflow keyword and the step target kinds,
   not the edges (constraint C5).
8. A no-dispatch assertion can name a command with no outgoing edge from the
   processor. A coverage report must not infer a possible dispatch path from
   that assertion.

#### 2.1.4 Grammar and Table Changes for Part A

The Scenarios section replaces these productions:

```text
state_view_scenario   = 'scenario' id '{' { sv_given | sv_then | comment | attribute } '}'
  (* one or more sv_given, or zero sv_given with empty_history = true;
     no when step; one or more sv_then *)
view_scenario         = 'scenario' id '{' { av_given | av_then | comment | attribute } '}'
  (* one or more av_given, or zero av_given with empty_history = true;
     no when step; one or more av_then *)
au_then               = 'then' '{' ( event_target | error_target | command_target ) step_body '}'
  (* command_target only when au_when has a processor_target;
     the command belongs to the same automation *)
```

The scenario attributes are `title`, `description`, `case`, and
`empty_history`. The step attributes add `expect_no_dispatch`.

The rows of the scenario table change as follows:

| Workflow | Given | When | Then | Cardinality |
| --- | --- | --- | --- | --- |
| state view | event | none | readmodel or error | one or more `given`, or zero `given` with `empty_history = true`, then zero `when` and one or more `then` |
| automation, action form | event or readmodel | processor or command | event or error, and also command when `when` is a processor | exactly one `when`, one or more `then` |
| automation, view form | event | none | readmodel of the same automation, or error | one or more `given`, or zero `given` with `empty_history = true`, then zero `when` and one or more `then` |

### 2.2 Part B: Stream Facts

#### 2.2.1 Stream Identity (L3)

`identity` is an optional attribute of `aggregate`. Its value is a `field_type`
traversal, in the local form `field_type.<id>` or in the qualified form
`field_type.<context>.<id>`. Another value is `EM101`.

The identity is the field type that names one stream of the aggregate.

Rule: an aggregate can have an `identity`. Then each event that declares
`aggregate = ` that aggregate must have at least one top-level field whose type
is the identity field type. A `field` block with that `type`, or a `fields`
list entry with that traversal, counts. A field with a built-in type string
does not count, even with the same name. A subfield does not count. An event
without such a field is `EM018`.

An aggregate without `identity` has no new rule.

```hcl
aggregate "booking" {
  identity = field_type.booking_id
}
```

#### 2.2.2 Lifecycle (L2)

A `lifecycle` is a new top-level block. It states the states of the streams of
one aggregate and the transitions between them.

```text
document           = { catalog | story | workshop_item | stream_item | workflow }
stream_item        = lifecycle
lifecycle          = 'lifecycle' id '{' { lifecycle_attribute | state | transition | invalid_transition } '}'
  (* exactly one aggregate attribute; one or more state blocks *)
state              = 'state' id '{' { attribute } '}'
transition         = 'transition' id '{' { attribute } '}'
  (* required: before, after, command, events *)
invalid_transition = 'invalid_transition' id '{' { attribute } '}'
  (* required: before, command, reason *)
```

The attributes are:

| Block | Attribute | Required | Value |
| --- | --- | --- | --- |
| `lifecycle` | `aggregate` | yes | `aggregate.<context>.<id>` |
| `lifecycle` | `title`, `description` | no | literal strings |
| `state` | `end` | no | Boolean. `true` states that the stream ends in this state. |
| `state` | `path` | no | `"main"`, `"cancel"`, `"failure"`, or `"compensation"` |
| `state` | `title`, `description` | no | literal strings |
| `transition` | `before` | yes | list of `state.<id>`. An empty list states that the transition starts the stream. |
| `transition` | `after` | yes | one `state.<id>` |
| `transition` | `command` | yes | `command.<workflow>.<id>` |
| `transition` | `events` | yes | non-empty list of `event.<context>.<id>` |
| `transition` | `title`, `description` | no | literal strings |
| `invalid_transition` | `before` | yes | non-empty list of `state.<id>` |
| `invalid_transition` | `command` | yes | `command.<workflow>.<id>` |
| `invalid_transition` | `reason` | yes | non-empty literal string in business words |
| `invalid_transition` | `title`, `description` | no | literal strings |

A `transition` states a valid move. The stream is in one of the `before`
states, and the command records the events. The stream then moves to the
`after` state. An `invalid_transition` states that the command is not valid in
each `before` state, for the given reason.

Identity and reference rules:

1. Lifecycle IDs have their own ID space. State IDs have one space inside each
   lifecycle. Transition and invalid transition IDs share one space inside each
   lifecycle. A duplicate is `EM002`.
2. `state.<id>` resolves only inside the lifecycle that contains the
   reference. Outside a lifecycle, the form `state.<id>` is `EM101`.
3. A record names a lifecycle part in the qualified forms `lifecycle.<id>`,
   `state.<lifecycle>.<id>`, `transition.<lifecycle>.<id>`, and
   `invalid_transition.<lifecycle>.<id>`.

The validator reports `EM017` when a lifecycle is not valid:

1. A second lifecycle names the same aggregate.
2. The lifecycle has no `state` block.
3. A transition has an empty `events` list, or an invalid transition has an
   empty `before` list.
4. One state and one command appear together in a transition and in an invalid
   transition.
5. A transition event declares an `aggregate` that is not the aggregate of the
   lifecycle.

A lifecycle adds no flow edge, no scenario, no board position, and no chapter
membership. The validator does not compare a transition with the flow edges or
with the scenarios. A transition whose command does not flow to its events
remains valid under these rules. A separate report can identify the disagreement
without preventing the IR.

On a command, `creates_aggregate = true` states that at least one successful
outcome creates a stream. Other successful outcomes can continue an existing
stream. The attribute does not require a lifecycle.
The validator does not compare the attribute with `before = []` and does not
infer either declaration from the other.
This RFC adds no requirement to write or change the attribute in existing models.

### 2.3 Part C: Workshop Records

#### 2.3.1 Attach Targets

In v0.7.0, `hotspot.on` can name a catalog item, a workflow, an owner, an
actor, or a qualified element. This RFC uses one set of attach targets for
`hotspot`, `evidence`, and `decision`. The set is the v0.7.0 set plus these
forms:

| Form | Part that adds it | Records that accept it |
| --- | --- | --- |
| `lifecycle.<id>`, `state.<lifecycle>.<id>`, `transition.<lifecycle>.<id>`, `invalid_transition.<lifecycle>.<id>` | B | all three |
| A field reference (section 2.4.1) | D | all three |
| `decision.<id>` | C | `hotspot`, `evidence` |
| `hotspot.<id>` | C | `evidence` |

Each `on` names one attach target, as in v0.7.0. Another target kind is
`EM101`. An unknown target is `EM102`.

A text value that this RFC requires to be non-empty is `EM007` when it is
empty or holds only whitespace. The rule applies to the `reason` of an
invalid transition and of a decision, to `statement`, and to each string of
`options`.

#### 2.3.2 Evidence (L5)

An `evidence_source` is a new top-level block. It names one place that
evidence comes from.

| Attribute | Required | Value |
| --- | --- | --- |
| `kind` | yes | `"document"`, `"code"`, `"application"`, or `"person"` |
| `location` | no | literal string, for example a file path, a URL, a code root, or the role of a person |
| `title`, `description` | no | literal strings |

An `evidence` is a new top-level record. It states that one source supports one
attach target.

| Attribute | Required | Value |
| --- | --- | --- |
| `on` | yes | one attach target |
| `source` | for `"stated"` and `"implied"` | `evidence_source.<id>` |
| `certainty` | yes | `"stated"`, `"implied"`, or `"assumed"` |
| `location` | no | literal string inside the source, for example a section and a page, or a path and a line |
| `title`, `description` | no | literal strings |

The certainty values mean:

| Value | Meaning |
| --- | --- |
| `"stated"` | The source says it clearly. |
| `"implied"` | It follows from the source. |
| `"assumed"` | No source gives it. The author filled the gap. |

Rules:

1. An unknown `kind` or `certainty` is `EM008`.
2. An `evidence` record with `"stated"` or `"implied"` and no `source` is
   `EM000`. An `"assumed"` record can omit `source`, because no source gives
   the fact. If it names a source, that source is the place next to the gap.
3. Several `evidence` records can attach to one target.
4. An `evidence` record never changes validity, severity, or another model
   fact. A certainty edit changes only that record.

#### 2.3.3 Decision (L6)

A `decision` is a new top-level record. It states one choice that shapes the
model, and its reason.

| Attribute | Required | Value |
| --- | --- | --- |
| `statement` | yes | non-empty literal string |
| `reason` | yes | non-empty literal string |
| `kind` | no | `"choice"` or `"accepted_debt"`. The effective value is `"choice"` when omitted. |
| `signal` | no | one judgment code from `"EM401"` to `"EM406"`. Only with `kind = "accepted_debt"`. |
| `on` | no | one attach target. When omitted, the decision is about the whole model. |
| `title`, `description` | no | literal strings |

Rules:

1. An unknown `kind` or `signal` value is `EM008`. `signal` on a decision whose
   effective kind is `"choice"` is `EM000`.
2. A decision whose `on` names a hotspot is `EM101`.
   With RFC 0003, the hotspot's `resolution` names the decision that owns its
   answer and reason. The decision does not point back to the hotspot.
3. A decision never changes a diagnostic. A decision with `signal = "EM403"`
   does not remove `EM403` and does not change its severity. A tool can show
   the decision next to the signal.

Each decision keeps one statement and one reason.
For a choice that affects a workflow, `on` can name that workflow.
For a choice about the whole model, omit `on`.
The language does not add a list of targets for an arbitrary subset of elements.

#### 2.3.4 Kinds of Open Records (L7)

A `hotspot` gains four optional attributes:

| Attribute | Value |
| --- | --- |
| `kind` | `"question"`, `"assumption"`, or `"request"`. The effective value is `"question"` when omitted. |
| `category` | `"action"`, `"data"`, `"next"`, `"rule"`, `"example"`, `"view"`, `"who"`, or `"time"` |
| `options` | list of non-empty literal strings: the answers that the author offers |
| `concerns` | the model part that a request concerns |

The kinds mean:

| Kind | Meaning | Text of `question` |
| --- | --- | --- |
| `"question"` | Information is missing. | The question to a person. |
| `"assumption"` | The author filled a gap. A person must confirm it. | The assumption, as a question to confirm. |
| `"request"` | A change is necessary in another part of the model. | The change, as a question to the owner of that part. |

The categories are the eight categories of section K11 of the method contract.

| Category | The question is about |
| --- | --- |
| `"action"` | a button or a link |
| `"data"` | a field or a form |
| `"next"` | the result of an action |
| `"rule"` | a step that can refuse |
| `"example"` | a real case for a rule or a number |
| `"view"` | a list, a total, or a display |
| `"who"` | the person who does an action, or must not do it |
| `"time"` | a date, a wait, a late event, or a repeated event |

The values of `concerns` are `"event"`, `"aggregate"`, `"field_type"`,
`"command"`, `"readmodel"`, `"screen"`, `"processor"`, `"scenario"`,
`"workflow"`, `"board"`, `"chapter"`, `"actor"`, `"lifecycle"`, and
`"field_source"`. The values `"lifecycle"` and `"field_source"` exist only
when the language owners accept Part B and Part D.

Rules:

1. An unknown `kind`, `category`, or `concerns` value is `EM008`.
2. If the effective kind is `"request"`, `concerns` is required. A missing
   `concerns` is `EM000`. `concerns` on another kind is `EM000`.
3. The language sets no count for `options`. The count is a rule of the method,
   not of the language.
4. The effective `status` alone controls `EM406`, as in v0.7.0. `kind`,
   `category`, `options`, and `concerns` never change `EM406` or its severity.
5. Part C does not need RFC 0003. RFC 0003 depends on the decision records of
   Part C and adds an optional `resolution = decision.<id>` to a hotspot.
   The link records the answer to a question, assumption, or request.
   It is legal in either status and never supplies or changes status.
   Reopening preserves the decision and the reference.

### 2.4 Part D: Field Facts

#### 2.4.1 Field References

Part D adds one reference form: an element reference, then `.field.`, then a
field name. Each descent into a subfield adds `.field.` and its name.

| Form | Example |
| --- | --- |
| Event field | `event.booking.booking_opened.field.guest_name` |
| Field of a local workflow element | `command.open_booking.field.guest_name` |
| Field of a workflow-qualified element | `command.open_booking.open_booking.field.guest_name` |
| Nested field | `command.open_booking.field.address.field.city` |
| Field inside a list item | `command.open_booking.field.items.field.unit_price` |

The element kinds are `event`, `command`, `readmodel`, `screen`, and
`processor`. The first field name is the label of a `field` block of the
element, or the last segment of an entry of its `fields` list.
Each later name resolves to a `subfield` of the preceding field or subfield.
A missing name is `EM102`.

A reference names a field definition, not a runtime value.
If an ancestor has `cardinality = "List"`, its descendant reference names the
field definition inside each list item. The form adds no index or row selector.
It defines no matching of rows, joins, or executable mapping between lists.
These limits also apply to lists nested inside other lists.

The lookup is exact at every level.
The literal segment `field` separates the form from v0.7.0 references.
Probes Q10 to Q12 show that v0.7.0 rejects the top-level form.
Longer paths extend only that new form and change no existing resolution.

#### 2.4.2 Field Source (L1)

A `field_source` is a new unlabeled block inside a workflow. A workflow can
have zero or more.

```hcl
field_source {
  inputs = [screen.booking_form.field.name]
  target = command.open_booking.field.guest_name
}
```

| Attribute | Required | Value |
| --- | --- | --- |
| `target` | yes | one field reference |
| `inputs` | yes | non-empty list of field references |
| `description` | no | literal string, for example the rule of a derived value |

The references use the workflow-local form for elements of the same workflow
and the qualified form for events.

Rules:

1. The element of each input must connect to the element of the target by one
   canonical edge of this workflow, from the input to the target. Otherwise,
   the block is `EM202`.
2. If the target is a field of an event or of a command, `inputs` has exactly
   one entry. More entries are `EM202`.
3. If the target is a field of a read model, a screen, or a processor, `inputs`
   has one or more entries.
4. A second `field_source` with the same target in the same workflow is
   `EM202`.
5. The validator does not compare the types or units of the inputs and target.
   A source can describe an unchanged copy or a conversion.
6. These rules also apply to subfields. The owning element, not the nested
   path or list item, determines the required canonical edge.

With one input, the target can copy the input value or derive a value from it.
The names, types, and units can differ.
For a conversion, `description` states the rule, for example a change from
integer cents to a decimal currency amount.
With several inputs, `description` states how the target derives from them.
The language stores the rule as prose and does not execute it.
It has no formula language (constraint C3).

For example, a checkout screen can supply integer cents for each item.
Its command can record a decimal currency amount for each item.
The screen connects directly to the command.
Both elements declare `items` as a list with the named subfields.
This workflow-local source states the conversion without selecting or matching
individual rows:

```hcl
field_source {
  description = "Convert the item price from integer cents to a decimal currency amount."
  inputs      = [screen.checkout.field.items.field.unit_price_cents]
  target      = command.submit_order.field.items.field.unit_price
}
```

A field without a `field_source` has no stated source. The language never
infers a source from equal names. The same event can have different field
sources in each workflow that records it, because each workflow states the
sources along its own edges.

A `field_source` adds no flow edge. It changes no scenario rule and no
existing diagnostic.

#### 2.4.3 Key Flags (L10)

`correlation_key` and `deduplication_key` are optional Boolean attributes of
`field` and `subfield` blocks.

| Attribute | `true` states |
| --- | --- |
| `correlation_key` | The value links an outside fact to an entity of the modeled system. |
| `deduplication_key` | A second delivery with the same value records no new fact. |

A value that is not a Boolean is `EM007`. The flags add no other rule, no
diagnostic, and no scenario requirement. The validator never infers a flag
from a field name or from the `external` flag of a context.

### 2.5 Deferred Items

| Item | Reason for the deferral | Condition to open it again |
| --- | --- | --- |
| L11: `can` and `cannot` lists on `actor` | `can` states again the fact that `screen.actor` and `screen.to` already state: who issues a command. The analysis of v0.4.0 (finding F5) shows the cost of one fact stated twice. A command list on `actor` also adds a reference from a catalog record into the workflows. Part A covers the scenario need with `case = "authorization"`. | A product need for authorization data that `screen.actor` cannot express. A candidate design is a separate `permission` record. |
| L12: `freshness` on `readmodel` | The values `instant`, `seconds`, and `minutes` have no definition. Freshness is a property of an implementation, not of the information flow. `description` holds it today. | A definition of each value, and a tool that reads it. |

### 2.6 Not Proposed

The skill design also names features that it does not propose. This RFC keeps
these decisions:

| Not proposed | Reason |
| --- | --- |
| A `storyline` block | Several scenarios, or ordered `given` steps, already encode a storyline. |
| A mapping or calculation language | Constraint C3 rejects it. `field_source` states the inputs without a formula. |
| Chapter membership for events | Chapters are membership sets of workflows (RFC 0004). The chapter of an event follows from its workflows. |
| Facts ledger, carry-forward list, stressors, estimates, analysis history | These are working files of one run, not model facts. |
| Stored coverage values | A tool computes coverage from the IR. |
| Timeline notes, for example predecessor and trigger | Edges and `board.workflows` hold them. Part B holds the preconditions. |

### 2.7 Diagnostic Registry Changes

The Diagnostics and Profiles section adds these core codes:

| Code | Kind | Condition |
| --- | --- | --- |
| `EM017` | core | A lifecycle is not valid: a second lifecycle for one aggregate, no state, an empty required list, one state and command pair that is both valid and invalid, or a transition event of another aggregate. |
| `EM018` | core | An event of an aggregate with an `identity` has no field of the identity type. |
| `EM202` | core | A field source is not valid: an input does not reach the target along one canonical edge of the workflow, an event or command field has more than one input, or a second field source names the same target. |
| `EM304` | core | A scenario attribute or a step attribute does not fit the pattern or the form of its scenario: `case`, `empty_history`, or `expect_no_dispatch`. |
| `EM305` | core | A scenario states that the processor issues a command and also that it does not issue it. |

The sentence on core codes changes from "Codes `EM000` to `EM303`" to "Codes
`EM000` to `EM305`". The retired codes stay retired. No judgment code changes,
and the profile table does not change.

These existing conditions grow:

| Code | Added condition |
| --- | --- |
| `EM007` | A text value that this RFC requires to be non-empty is empty or holds only whitespace. |
| `EM101` | `state.<id>` outside a lifecycle, a `then` command of another workflow, an `identity` that is not a `field_type` traversal, or a record `on` that names a target kind that the record does not accept. |
| `EM301` | A view scenario with `empty_history = true` and a `given` step. |
| `EM303` | The table of allowed targets now accepts a `then` command in an `automation` action form scenario whose `when` step targets a processor. |

## 3. Compatibility and Migration

This proposal is additive (constraint C2). Every v0.7.0 model stays valid and
keeps its meaning:

1. Each new attribute, block, and target is `EM000`, `EM301`, `EM303`, or
   `EM102` in v0.7.0 (Appendix A). Thus, no valid v0.7.0 model contains one.
2. Each new rule applies only to new syntax. `EM017` needs a `lifecycle`.
   `EM018` needs an `identity`. `EM202` needs a `field_source`. `EM304` and
   `EM305` need a new attribute or a `then` command step.
3. The profile table does not change. Each valid v0.7.0 model keeps its set of
   diagnostic codes and severities.
4. The IR of a v0.7.0 model gets new fields that are absent or empty. No
   existing IR field changes.
5. `fmt` gives the same text for every v0.7.0 file.

No migration is necessary. `migrate` does not change.

An implementation of v0.7.0 rejects the new syntax. Authors need an
implementation of the future specification revision before they write it.

Authors can move facts from `description`, from a scenario `comment`, and from
files next to the model into the new blocks. Tools must not do this
automatically, because prose does not separate facts reliably.

## 4. Validation, Formatter, and Typed-IR Impact

### 4.1 Validation

The validator runs the new rules inside the v0.7.0 steps:

| Step | Junction | New work |
| --- | --- | --- |
| Parse each member file | S | New blocks and attributes in the schema. |
| Join the files into one model | C | None. New top-level blocks have no order meaning. |
| Resolve references | C | `state.*`, `lifecycle.*`, `transition.*`, `invalid_transition.*`, `evidence_source.*`, `decision.*`, field references, and the new attach targets. |
| Apply structure, flow, and scenario rules | S | `EM017` and `EM018` with the structure rules. `EM202` with the flow rules, after the edges resolve. `EM304` and `EM305` with the scenario rules. |
| Apply judgment rules and map severity by profile | C | None. |
| Build the IR | C | New IR fields. Any core error prevents the IR, as in v0.7.0. |

A summation junction (S) combines results that are independent. A control
junction (C) enforces an order.

### 4.2 Formatter

The formatter keeps the v0.7.0 groups: metadata, ownership and status,
semantic configuration, the `fields` list, relationships, then nested blocks.
It places the new attributes as follows:

| Block | New attribute order |
| --- | --- |
| `scenario` | semantic configuration: `case`, then `empty_history` |
| scenario step | `expect_no_dispatch` directly after `expect_empty_list` |
| `aggregate` | semantic configuration: `identity` |
| `lifecycle` | semantic configuration: `aggregate`. Nested blocks keep their source order. |
| `state` | semantic configuration: `end`, then `path` |
| `transition` | semantic configuration: `command`, then `events`. Relationships: `before`, then `after`. |
| `invalid_transition` | semantic configuration: `command`, then `reason`. Relationships: `before`. |
| `evidence_source` | semantic configuration: `kind`, then `location` |
| `evidence` | semantic configuration: `certainty`, then `location`. Relationships: `source`, then `on`. |
| `decision` | semantic configuration: `kind`, `signal`, `statement`, then `reason`. Relationships: `on`. |
| `hotspot` | semantic configuration: `kind`, `category`, `question`, `options`, then `concerns`. Relationships: `resolution` if RFC 0003 is accepted, then `on`. |
| `field_source` | metadata: `description`. Relationships: `inputs`, then `target`. |
| `field`, `subfield` | `correlation_key`, then `deduplication_key`, directly after `id_attribute` |

The formatter never adds or removes a new attribute, never writes an effective
value, and keeps the order of every list. Formatting stays idempotent.

### 4.3 Typed IR

| IR owner | New fields | Order |
| --- | --- | --- |
| Scenario | `case` (absent when omitted), `empty_history` | none |
| Scenario step | `command` target, `expect_no_dispatch` | Steps keep source order. |
| Aggregate | `identity` (qualified field type ID) | none |
| Model | `lifecycles` | Byte order of lifecycle IDs. States, transitions, and invalid transitions in byte order of their IDs. `before` and `events` lists keep source order. |
| Model | `evidence_sources`, `evidence`, `decisions` | Byte order of IDs. |
| Hotspot | `hotspot_kind` (effective), `category`, `options`, `concerns`. With RFC 0003, optional `resolution` holds the qualified decision ID, not copied answer text. | `options` keeps source order. |
| Workflow | `field_sources`, with complete nested paths in `inputs` and `target`, and the stated `description` | Byte order of the target reference text. `inputs` keep source order. |
| Field and subfield | `correlation_key`, `deduplication_key` | none |

Some keys differ from the source names. The IR already uses `kind` for the
block kind of an element, so `hotspot.kind` becomes `hotspot_kind`, as
`screen.kind` became `screen_kind` in v0.7.0. For the same reason,
`evidence_source.kind` becomes `source_kind` and `decision.kind` becomes
`decision_kind`.

Each resolved field reference retains its qualified element ID and the ordered
field names from the top-level field to the final subfield.
List ancestors remain field definitions, not selected rows.
Two different nested paths must remain distinct in the IR.

No new fact enters the `Edges` list. The names `before` and `after` differ
from `from` and `to` on purpose. No reader and no tool can take them for flow
edges.

### 4.4 Interchange and Agent Skill

`scenarioAllows` in `internal/interchange/import_policy.go` copies the scenario
rules of the validator. Change rule 11 of the implementation architecture guide
applies. The upstream JSON format has no field for most new facts. Export
follows the existing policy for data that the format cannot hold, and it does
not invent an event for a record.

The implementation ships an agent skill that copies the language. Change rule
20 of the implementation architecture guide applies. The skill reference
`language-v0.7.md` tells agents not to write `expect_no_dispatch` or a
field-source traversal. The same change must update these sentences.

Implementation acceptance requires matching schema, validator, formatter, IR,
interchange, skill, example, and regression-test changes. These changes are
outside this specification-only proposal.

### 4.5 Tool Reports (Not Normative)

The skill design asks the `emhcl` tool for reports. This table names the IR
facts that each report can read with this RFC. The reports stay outside
`validate` (constraint C7).

| Report in the skill design | IR facts from this RFC |
| --- | --- |
| T3 gate report | Open hotspots by `hotspot_kind` and `concerns`. Aggregates without a lifecycle. |
| T4 scenario coverage | `case` of each scenario, grouped by command and by read model. |
| T6 trace and impact | `field_sources` along the edges. |
| T10 lifecycle diagnostics | Invalid transitions, matched with scenarios that have `case = "state_violation"` and the same command. States with no transition into them. Paths with no `end` state. |

Consistency reports compare declarations after core validation and IR creation.
They do not rewrite declarations, add core errors, or add judgment signals.
If a comparison finds disagreement, the valid model still produces its IR.
An unresolved reference or another core error still prevents the IR.

A report can compare lifecycle command-to-event pairs with workflow edges.
It can also compare positive dispatch assertions with processor-to-command
edges. A negative dispatch assertion without an edge is not a disagreement.
A report can compare the capability stated by `creates_aggregate` with lifecycle
starts, but it must distinguish absent lifecycle detail from contradictory detail.

These reports read the same declarations and resolved references as other tools.
Their design and commands remain outside this RFC.

## 5. Examples and Acceptance Tests

### 5.1 Complete Example

The model below uses all four parts. The current CLI rejects the new
constructs. Remove the new blocks and attributes, and the three scenarios that
need Part A. The rest is a valid v0.7.0 model (probe Q13).

```hcl
board {
  workflows = [
    workflow.open_booking,
    workflow.confirm_booking,
    workflow.cancel_booking,
    workflow.open_bookings,
    workflow.record_deposit,
  ]
}

actor "guest" {
  auth_required = false
}

bounded_context "booking" {
  field_type "booking_id" {
    type         = "UUID"
    id_attribute = true
  }

  field_type "guest_name" {
    type = "String"
  }

  field_type "payment_reference" {
    type = "String"
  }

  field_type "amount" {
    type = "Decimal"
  }

  aggregate "booking" {
    identity = field_type.booking_id
  }

  event "booking_opened" {
    aggregate = aggregate.booking
    fields    = [field_type.booking_id, field_type.guest_name]
  }

  event "booking_confirmed" {
    aggregate = aggregate.booking
    fields    = [field_type.booking_id]
  }

  event "booking_canceled" {
    aggregate = aggregate.booking
    fields    = [field_type.booking_id]
  }

  event "deposit_recorded" {
    aggregate = aggregate.booking
    fields    = [field_type.booking_id, field_type.payment_reference, field_type.amount]
  }
}

bounded_context "payments" {
  external = true

  event "payment_received" {
    field "booking_reference" {
      type            = "String"
      correlation_key = true
    }

    field "payment_reference" {
      type              = "String"
      deduplication_key = true
    }

    field "paid_amount" {
      type = "Decimal"
    }
  }
}

lifecycle "booking" {
  aggregate = aggregate.booking.booking

  state "open" {
    path = "main"
  }

  state "confirmed" {
    end  = true
    path = "main"
  }

  state "canceled" {
    end  = true
    path = "cancel"
  }

  transition "open_booking" {
    command = command.open_booking.open_booking
    events  = [event.booking.booking_opened]
    before  = []
    after   = state.open
  }

  transition "confirm_booking" {
    command = command.confirm_booking.confirm_booking
    events  = [event.booking.booking_confirmed]
    before  = [state.open]
    after   = state.confirmed
  }

  transition "cancel_booking" {
    command = command.cancel_booking.cancel_booking
    events  = [event.booking.booking_canceled]
    before  = [state.open]
    after   = state.canceled
  }

  invalid_transition "confirm_canceled_booking" {
    command = command.confirm_booking.confirm_booking
    reason  = "A canceled booking cannot be confirmed."
    before  = [state.canceled]
  }
}

state_change "open_booking" {
  screen "booking_form" {
    actor = actor.guest
    to    = [command.open_booking]

    field "name" {
      type = field_type.booking.guest_name
    }
  }

  command "open_booking" {
    fields = [field_type.booking.booking_id, field_type.booking.guest_name]
    to     = [event.booking.booking_opened]
  }

  field_source {
    inputs = [screen.booking_form.field.name]
    target = command.open_booking.field.guest_name
  }

  field_source {
    inputs = [command.open_booking.field.guest_name]
    target = event.booking.booking_opened.field.guest_name
  }

  scenario "booking_is_opened" {
    case = "happy_path"

    when {
      command = command.open_booking
    }

    then {
      event = event.booking.booking_opened
    }
  }
}

state_change "confirm_booking" {
  screen "booking_details" {
    actor = actor.guest
    to    = [command.confirm_booking]
  }

  command "confirm_booking" {
    fields = [field_type.booking.booking_id]
    to     = [event.booking.booking_confirmed]
  }

  scenario "open_booking_is_confirmed" {
    case = "happy_path"

    given {
      event = event.booking.booking_opened
    }

    when {
      command = command.confirm_booking
    }

    then {
      event = event.booking.booking_confirmed
    }
  }

  scenario "canceled_booking_is_not_confirmed" {
    case = "state_violation"

    given {
      event = event.booking.booking_opened
    }

    given {
      event = event.booking.booking_canceled
    }

    when {
      command = command.confirm_booking
    }

    then {
      error = "A canceled booking cannot be confirmed."
    }
  }
}

state_change "cancel_booking" {
  screen "booking_details" {
    actor = actor.guest
    to    = [command.cancel_booking]
  }

  command "cancel_booking" {
    fields = [field_type.booking.booking_id]
    to     = [event.booking.booking_canceled]
  }

  scenario "open_booking_is_canceled" {
    case = "happy_path"

    given {
      event = event.booking.booking_opened
    }

    when {
      command = command.cancel_booking
    }

    then {
      event = event.booking.booking_canceled
    }
  }
}

state_view "open_bookings" {
  readmodel "open_bookings" {
    question = "Which bookings are open?"
    fields   = [field_type.booking.booking_id, field_type.booking.guest_name]
    from     = [event.booking.booking_opened, event.booking.booking_canceled]
  }

  field_source {
    inputs = [event.booking.booking_opened.field.guest_name]
    target = readmodel.open_bookings.field.guest_name
  }

  scenario "no_booking_yet" {
    empty_history = true

    then {
      expect_empty_list = true
      readmodel         = readmodel.open_bookings
    }
  }

  scenario "opened_booking_appears" {
    case = "appear"

    given {
      event = event.booking.booking_opened
    }

    then {
      readmodel = readmodel.open_bookings
    }
  }

  scenario "canceled_booking_disappears" {
    case = "disappear"

    given {
      event = event.booking.booking_opened
    }

    given {
      event = event.booking.booking_canceled
    }

    then {
      expect_empty_list = true
      readmodel         = readmodel.open_bookings
    }
  }
}

automation "record_deposit" {
  processor "deposit_translator" {
    from = [event.payments.payment_received]
    to   = [command.record_deposit]

    field "payment_reference" {
      type = field_type.booking.payment_reference
    }
  }

  command "record_deposit" {
    fields = [field_type.booking.booking_id, field_type.booking.payment_reference, field_type.booking.amount]
    to     = [event.booking.deposit_recorded]
  }

  field_source {
    inputs = [event.payments.payment_received.field.payment_reference]
    target = processor.deposit_translator.field.payment_reference
  }

  scenario "payment_becomes_deposit" {
    case = "happy_path"

    given {
      event = event.payments.payment_received
    }

    when {
      processor = processor.deposit_translator
    }

    then {
      command = command.record_deposit
    }
  }

  scenario "repeated_payment_is_ignored" {
    case = "business_duplicate"

    given {
      event = event.booking.deposit_recorded
    }

    given {
      event = event.payments.payment_received
    }

    when {
      processor = processor.deposit_translator
    }

    then {
      expect_no_dispatch = true
      command            = command.record_deposit
    }
  }
}

evidence_source "booking_policy" {
  kind     = "document"
  location = "docs/booking-policy.pdf"
}

evidence "canceled_booking_rule" {
  certainty = "stated"
  location  = "section 2, page 3"
  source    = evidence_source.booking_policy
  on        = invalid_transition.booking.confirm_canceled_booking
}

evidence "payment_reference_is_unique" {
  description = "No source states that a payment reference is unique."
  certainty   = "assumed"
  on          = event.payments.payment_received.field.payment_reference
}

decision "one_open_bookings_list" {
  kind      = "accepted_debt"
  signal    = "EM403"
  statement = "The open bookings list reads two events."
  reason    = "The guest sees one list. A split gives two lists with one purpose."
  on        = readmodel.open_bookings.open_bookings
}

hotspot "refund_rule" {
  kind     = "assumption"
  category = "rule"
  question = "Does the guest lose the deposit after a cancellation?"
  options  = ["The guest loses the deposit.", "The guest gets the deposit back."]
  on       = command.cancel_booking.cancel_booking
}

hotspot "late_cancellation_scenario" {
  kind     = "request"
  question = "Which scenario states a cancellation on the day of the booking?"
  concerns = "scenario"
  on       = workflow.cancel_booking
}
```

### 5.2 Acceptance Tests

Part A:

| Source condition | Required result |
| --- | --- |
| `case = "happy_path"` in a `state_change` scenario | Valid. The IR holds the case. |
| `case = "appear"` in a `state_change` scenario | `EM304` |
| `case = "state_violation"` in an `automation` view form scenario | `EM304` |
| `case = "happy"` | `EM008` |
| `case = 1` | `EM007` |
| `case = "refused_input"` and a `then` event step | Valid. The validator does not compare the case with the steps. |
| `state_view` scenario with no `given` step and no `empty_history` | `EM301`, as today |
| `state_view` scenario with no `given` step and `empty_history = true` | Valid |
| Empty-history view scenario with no `case` | Valid. The IR retains `empty_history = true` and no case. A report can count it separately. |
| `empty_history = true` and a `given` step | `EM301` |
| `automation` view form scenario with no `given` step and `empty_history = true` | Valid |
| `empty_history` on a `state_change` scenario | `EM304` |
| `empty_history` on an `automation` scenario with a `when` step | `EM304` |
| Action form, `when` processor, `then` local command | Valid |
| Action form, `when` command, `then` command | `EM303`, as today |
| `then` command in a `state_change` scenario | `EM303`, as today |
| `then { command = command.<other_workflow>.<id> }` | `EM101` |
| `expect_no_dispatch = true` on a `then` event step | `EM304` |
| `expect_no_dispatch = true` and a field block on the same step | `EM304` |
| One scenario states that a command is issued and is not issued | `EM305` |
| `then` command that the processor `to` list does not name | Valid |
| `expect_no_dispatch = true` for a local command with no edge from the processor | Valid. The IR retains the negative assertion. No possible dispatch path is inferred. |

Part B:

| Source condition | Required result |
| --- | --- |
| `identity` set, and each event of the aggregate has a field of the identity type | Valid |
| `identity` set, and one event of the aggregate has no field of that type | `EM018` at that event |
| `identity` set, and the event field has the same name but a built-in type | `EM018` |
| `identity = "UUID"` | `EM101` |
| No `identity`, and events without an identity field | Valid, as today |
| The lifecycle of section 5.1 | Valid |
| Two lifecycles for one aggregate | `EM017` |
| A lifecycle with no `state` block | `EM017` |
| A transition with `events = []` | `EM017` |
| An invalid transition with `before = []` | `EM017` |
| An invalid transition with `reason = " "` | `EM007` |
| One state and one command in a transition and in an invalid transition | `EM017` |
| A transition event that declares another aggregate | `EM017` |
| `state.open` inside a workflow | `EM101` |
| `state.missing` inside a lifecycle | `EM102` |
| A transition whose command does not flow to its events | Valid. The validator does not compare them. |
| `creates_aggregate = true` with both a starting transition and a transition that continues an existing stream | Valid. The flag states a capability, not every outcome. |
| `creates_aggregate = true` with no lifecycle | Valid. No lifecycle is inferred or required. |
| `creates_aggregate = true` without a stated starting transition | No new core error. A separate report can identify missing or conflicting lifecycle detail. |
| Rename a state | `EM102` at each reference to the old ID |

Part C:

| Source condition | Required result |
| --- | --- |
| `evidence` with `on`, `source`, and `certainty` | Valid |
| `certainty = "likely"` | `EM008` |
| `evidence` with `certainty = "stated"` and no `source` | `EM000` |
| `evidence` with `certainty = "assumed"` and no `source` | Valid |
| `evidence` whose `on` names another `evidence` | `EM101` |
| `evidence` whose `on` names a field reference | Valid, if Part D is accepted |
| `decision` whose `on` names a hotspot | `EM101` |
| `decision` with `kind = "accepted_debt"` and `signal = "EM403"` | Valid. `EM403` stays, with the same severity in each profile. |
| `signal` on a decision without `kind = "accepted_debt"` | `EM000` |
| `signal = "EM201"` | `EM008` |
| `statement = ""` | `EM007` |
| A decision on one workflow, or with no `on` | Valid. It applies to that workflow or the whole model. |
| Hotspot with `kind = "request"` and no `concerns` | `EM000` |
| Hotspot with `concerns` and no `kind` | `EM000` |
| Open hotspot with `kind = "assumption"` | `EM406`, as for every open hotspot |
| Resolved hotspot with `kind = "request"` | No `EM406` |
| Hotspot with `resolution = decision.<existing_id>` under RFC 0003 | Valid in either status. The decision owns the answer and reason. |
| Reopen a hotspot with a decision link | The link and decision survive. Only status and its `EM406` result change. |
| Change the linked decision's statement or reason | Displayed answer changes. Hotspot status and `EM406` do not change. |
| Rename a decision referenced by a hotspot | `EM102` at each unrepaired reference |
| `options = ["Keep it."]` | Valid. The language sets no count. |
| `options = [""]` | `EM007` |
| Move every record into another member file | Identical IR and identical diagnostic codes and severities |

Part D:

| Source condition | Required result |
| --- | --- |
| Screen field to command field, along `screen.to` | Valid |
| Command field to event field, along `command.to` | Valid |
| Event field to read model field, with the event in `readmodel.from` | Valid |
| An input element with no canonical edge to the target element | `EM202` |
| An event field as the input of a command field | `EM202`. The edge runs from the command to the event. |
| Two inputs for a command field | `EM202` |
| Two inputs for a read model field | Valid |
| Two `field_source` blocks with the same target in one workflow | `EM202` |
| A field name that the element does not declare | `EM102` |
| A declared subfield, for example `event.a.b.field.c.field.d` | Valid. The IR retains the complete path. |
| A subfield of a field with `cardinality = "List"` | Valid. The reference names the field definition inside list items, not a selected row. |
| A descendant inside two nested lists | Valid. The reference selects no rows and implies no join. |
| A missing subfield in an otherwise resolved path | `EM102` |
| Rename a subfield that a field source or record names | `EM102` at each reference to the old name |
| A numeric index or row selector in a field reference | `EM101`. The reference form accepts field names only. |
| Input and target with different types or units, with a stated conversion | Valid. The IR retains the input, target, and description. |
| Two nested target paths with the same final name under different parents | Distinct targets. They do not trigger the duplicate-target rule. |
| Two field sources that name the same nested target | `EM202` |
| `correlation_key = "yes"` | `EM007` |
| `deduplication_key = true` on a field of an internal event | Valid, with no diagnostic |

Compatibility:

| Source condition | Required result |
| --- | --- |
| Every valid v0.7.0 model | Valid, with the same diagnostic codes and severities. The IR has the same fields, plus new fields that are absent or empty. |
| Every v0.7.0 file | `fmt` gives the same text. |
| `fmt` twice on the example of section 5.1 | The second run changes nothing. |
| A model with new syntax under a v0.7.0 implementation | Rejected, as Appendix A shows. |
| Lifecycle or positive dispatch declarations disagree with flow, with no other core error | The IR remains available. A separate comparison report can identify disagreement. |

## 6. Alternatives and Axiomatic Design Analysis

This section uses the method of Kim, Suh, and Kim, *Design of Software Systems
Based on Axiomatic Design* (1991), in the architecture form of the
[analysis of v0.4.0](../axiomatic-design-analysis.md). A functional requirement
(FR) is one outcome with a test. A design parameter (DP) is the language rule
that gives the FR. In a design matrix, `X` means that a change to the DP in the
column changes the FR in the row. `0` means no material influence, and the text
gives the reason. `?` means that the influence is unknown.

The analysis covers the new branch and its effects on the v0.7.0 design. The
v0.7.0 FRs and DPs are the ones of RFC 0004, section 1.2. The range is
accepted edits of structurally valid models, as in RFC 0004, section 6.2.

### 6.1 Needs

| Need | Source |
| --- | --- |
| N1: A coverage count is a count, not a judgment. Each scenario states its case. | L4, tool report T4 of the skill design |
| N2: Each observable behavior of a view and of an automation has a typed scenario: an empty start, an issued command, and no issued command. | L8, L9, gap report items 7 and 8 |
| N3: The model holds the identity and the lifecycle of each stream, so that each rejection scenario has a source in the model. | L2, L3 |
| N4: A reader finds why an element exists, where its evidence is, and how certain it is. | L5, L6 |
| N5: A skill hands work to another model part through a record in the model, never by the name of a skill. | L7, design rule 4 of the skill design |
| N6: A reader finds where each field value comes from, and which fields link and deduplicate outside facts. | L1, L10 |
| N7: Every v0.7.0 model and every v0.7.0 control stays as it is. | The request for this RFC, constraints C2 and C5 |

The skill design has one more need, N9: a change to one skill never changes the
result of another skill. This RFC serves N9 indirectly. Each fact that two
skills share becomes model content with one writer. Thus, no skill reads the
private output of another skill (design rules 2, 3, and 4 of the skill design).

N7 is a real limit on every acceptable design. This RFC states it as
constraints C2, C5, and C7. Section 6.4 shows that the new DPs meet it. It is
not a requirement that was moved out of the matrix to make the matrix
diagonal.

### 6.2 Requirements and Design Parameters

The acceptance criteria are proposed design targets, not measured results.

| FR | Outcome and proposed acceptance criterion | Need | DP | How the DP gives the FR |
| --- | --- | --- | --- | --- |
| FRA1 | Each scenario can state one case from a closed list that fits its form. A tool counts the cases from the IR alone. A case edit changes the diagnostics of that scenario only. | N1 | DPA1: `scenario.case`, with two closed groups that the form selects | The value is a closed list. No rule reads the steps. |
| FRA2 | A view scenario can state the read model before any event. A view scenario without a `given` step and without the mark still fails. | N2 | DPA2: `empty_history` | An explicit mark replaces the minimum count of `given` steps. |
| FRA3 | An action form scenario with a processor can state dispatch or no dispatch of a named command. Neither assertion requires a matching flow edge. | N2 | DPA3: a `then` command target and `expect_no_dispatch` | Each step keeps exactly one target. No scenario rule reads edges. |
| FRB1 | An aggregate can name its identity type. Each event of the aggregate carries a field of that type, or the model fails. | N3 | DPB1: `aggregate.identity` with `EM018` | An exact comparison of field types. |
| FRB2 | Each aggregate can have one lifecycle with states, valid transitions, invalid transitions with reasons, end states, and paths. Each reference resolves exactly. | N3 | DPB2: the top-level `lifecycle` block with `EM017` | Typed references to the aggregate, the commands, and the events. `EM017` rejects contradictions. |
| FRC1 | Each attach target can carry evidence with a source, a location, and a certainty. A certainty edit changes only that record. | N4 | DPC1: `evidence_source` and `evidence` records | The attach pattern of `hotspot`. |
| FRC2 | A decision states a choice or an accepted debt, with a reason. It never changes diagnostic policy. | N4 | DPC2: the `decision` record | The record owns content. Hotspots and evidence refer to it without letting it control status or severity. |
| FRC3 | Each open record states its kind, category, offered answers, and the part that a request concerns. With RFC 0003, it can link to the decision that owns its answer. Status alone controls `EM406`. | N4, N5 | DPC3: hotspot attributes and, with RFC 0003, the optional decision reference in `resolution` | Exact references retain one answer owner. No rule infers status from the answer. |
| FRD1 | A workflow can state copies and conversions between fields along its canonical edges. References reach nested fields and fields inside list items. The language adds no executable formulas or row selectors. | N6 | DPD1: the field reference form and the `field_source` block, with `EM202` | Exact lookup at each level. The owning elements determine the required edge. The IR retains the path and the stated conversion. |
| FRD2 | A field can state that it is a correlation key or a deduplication key. | N6 | DPD2: `correlation_key` and `deduplication_key` | Two flags that no rule reads. |

### 6.3 Design Matrix of the New Branch

The rows and the columns use the design order of section 6.5.

| | DPB1 | DPB2 | DPD1 | DPD2 | DPA1 | DPA2 | DPA3 | DPC2 | DPC3 | DPC1 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| FRB1 | X | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| FRB2 | 0 | X | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| FRD1 | 0 | 0 | X | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| FRD2 | 0 | 0 | 0 | X | 0 | 0 | 0 | 0 | 0 | 0 |
| FRA1 | 0 | 0 | 0 | 0 | X | 0 | 0 | 0 | 0 | 0 |
| FRA2 | 0 | 0 | 0 | 0 | 0 | X | 0 | 0 | 0 | 0 |
| FRA3 | 0 | 0 | 0 | 0 | 0 | 0 | X | 0 | 0 | 0 |
| FRC2 | 0 | X | X | 0 | 0 | 0 | 0 | X | 0 | 0 |
| FRC3 | 0 | X | X | 0 | 0 | 0 | 0 | X | X | 0 |
| FRC1 | 0 | X | X | 0 | 0 | 0 | 0 | X | 0 | X |

The off-diagonal cells have these mechanisms:

- FRC1, FRC2, and FRC3 under DPB2 and DPD1 are `X`. The lifecycle parts and
  the field references are attach targets. A rename or a removal of a state,
  a transition, or a field breaks each record that names it (`EM102`). The
  meaning of the record does not change. This is the reference repair that
  RFC 0004 keeps for every identity.
- FRC1 under DPC2 is `X`. An `evidence` record can attach to a `decision`, so
  a decision rename breaks it in the same way.
- FRC3 under DPC2 is `X`. A hotspot can name a decision in `on`.
  With RFC 0003, it can also name one in `resolution`.
  Renaming or removing that decision breaks each unrepaired reference.
  Editing the decision's statement changes the displayed answer, not hotspot status.

These zeros carry the argument:

- FRA1 under DPA2 and DPA3 is `0`. The form selects the group of case values,
  and the count of `when` steps alone selects the form. `empty_history` and a
  `then` command step do not change the count of `when` steps.
- FRB2 under DPB1 is `0`. A lifecycle names its aggregate, not the identity of
  the aggregate. No lifecycle rule reads `identity`.
- FRC2 under DPC3 is `0`. A decision on a hotspot is `EM101` for every kind of
  hotspot.
- FRC1 under DPC3 is `0`. Evidence can attach to every kind of hotspot.
- Hotspot status under DPC2 remains independent even though FRC3 includes a
  reference dependency. No decision edit sets the hotspot's status or kind.
- Each FRA row under DPB2 is `0`. No scenario rule reads a lifecycle. The tool
  report T10 reads both, outside the language (section 4.5).

The matrix is lower triangular, so the branch is decoupled. The diagonal is
`X` in each row. The block of the first seven rows is diagonal: Parts A and B
and the flags of Part D are uncoupled from each other.

### 6.4 Cross-Branch Influences with v0.7.0

Local matrices do not prove independence for the whole language. The first
table shows the effect of each new DP on each v0.7.0 FR.

| v0.7.0 FR | DPA1 | DPA2 | DPA3 | DPB1 | DPB2 | DPC1 | DPC2 | DPC3 | DPD1 | DPD2 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| FR1 typed integrity | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| FR2 board story | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| FR3 grouping | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| FR4 layout | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| FR5 policy | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| FR6 titles | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| FR7 pattern behavior | 0 | X | X | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| FR8 contract origin | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| FR9 determinism | X | X | X | X | X | X | X | X | X | X |
| FR10 workshop records | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

The reasons are:

- FR1 is `0` in each column. The new reference forms do not resolve in
  v0.7.0 (probes Q10 to Q12), and each lookup is exact. Thus, no existing
  resolution changes. `EM018` is the criterion of FRB1. It changes no
  resolution, no type binding, and no literal comparison of FR1.
- FR2 and FR3 are `0`. No new DP reads or writes `board` or `chapter`.
- FR4 is `0`. Each new top-level block has an IR sort key by ID. Field
  sources sort by the target reference text. No key uses a file name or a
  block position.
- FR5 is `0`. The RFC adds no judgment code (constraint C7). `decision.signal`
  and the hotspot attributes never change a severity. `EM406` reads only the
  effective status.
- FR6 is `0`. Each new block has an optional literal title.
- FR7 under DPA2 and DPA3 is `X`. These DPs extend the scenario table of the
  v0.7.0 pattern grammar (DP7). They change the result only for scenarios that
  use them. Each v0.7.0 scenario keeps its result. This is a parent and child
  link, not a new coupling.
- FR8 is `0`. No new rule reads the `external` flag. DPD2 states a role of a
  field, not the origin of a contract.
- FR9 is `X` in each column. Each new attribute needs a place in the formatter
  order, and each new IR list needs a sort key. Sections 4.2 and 4.3 give them.
  RFC 0001, RFC 0003, and RFC 0006 show the same influence: the formatter and
  the IR order follow the language.
- FR10 is `0`. No new block has `from` or `to`, a board entry, a chapter
  entry, or a scenario effect. The `before` and `after` attributes of a
  transition do not enter the `Edges` list.

Core validity is a summation over all core rules. A new core error prevents the
IR, as each v0.7.0 core error does. This is the v0.7.0 gate. It is not a new
influence of a profile.

The second table shows the effect of each v0.7.0 DP on each new FR. DP2 to DP6
and DP8 have no column, because their cells are `0` in each row.

| New FR | DP1 namespace | DP7 pattern grammar | DP10 workshop records | DP9 canonical order |
| --- | --- | --- | --- | --- |
| FRA1 | 0 | X | 0 | 0 |
| FRA2 | 0 | X | 0 | 0 |
| FRA3 | X | X | 0 | 0 |
| FRB1 | X | 0 | 0 | 0 |
| FRB2 | X | 0 | 0 | 0 |
| FRC1 | X | 0 | X | 0 |
| FRC2 | X | 0 | X | 0 |
| FRC3 | X | 0 | X | 0 |
| FRD1 | X | X | 0 | 0 |
| FRD2 | 0 | 0 | 0 | 0 |

The reasons are:

- DP1 is `X` for each FR with a reference. The new references use the exact
  lookup of DP1, and FRB1 compares the field types of DP1.
- DP7 is `X` for FRA1, FRA2, and FRA3, because the workflow keyword and the
  form select the rules. DP7 is `X` for FRD1, because the canonical edges of
  the pattern decide which field sources are valid.
- DP7 is `0` for FRB2. No lifecycle rule compares a transition with flow
  edges. The separate comparison reports of section 4.5 read both declarations
  without changing their validity.
- DP10 is `X` for Part C. The attach target set of `evidence` and `decision`
  is the set of `hotspot.on`, plus the new forms. DPC3 extends `hotspot`
  itself.
- DP9 is `0` in each row. Formatting never changes meaning, as in v0.7.0.

### 6.5 Class and Design Order

The whole mapping is lower triangular in this order:

1. The v0.7.0 DPs other than DP9, in the order of RFC 0004.
2. DPB1, DPB2, DPD1, and DPD2.
3. DPA1, DPA2, and DPA3.
4. DPC2, DPC3, and then DPC1.
5. DP9, the formatter order and the IR sort keys.

The mapping is decoupled. It has no coupled block and no `?` cell in the stated
range. A change to an earlier DP can force a change to a later DP. A change to
a later DP does not change an earlier FR.

Note (2026-12-10). The order above lists DPA2 and DPA3 as siblings of DP7.
In that placement, the cells of section 6.4 form a cycle: FR7 has `X` under
DPA2 and DPA3, and FRA2 and FRA3 have `X` under DP7. The mapping is then
coupled. The "parent and child link" of section 6.4 needs another placement.
FRA2 and FRA3 are children of the scenario table of RFC 0004 (DP7.3), next to
the scenario productions. In that sibling set, DPA2 owns the count of `given`
steps of a view scenario, and DPA3 owns the `then` command target. The
productions own the other targets and counts. DPA3 comes after the action
form, because a dispatch assertion needs an action form scenario whose `when`
step targets a processor. With this placement, the sibling set of the scenario
table is decoupled. The note changes no language rule. The design model in
`design/` uses this placement.

Note (2026-12-22). The statement above that the whole mapping has no `?` cell
covers the cells of sections 6.3 and 6.4 only. It does not cover the cells
between the v0.7.0 DPs and the v0.7.0 FRs. RFC 0004 gives no complete matrix
for them. The design model in `design/` states them, most of them as
inferences, and with them the level 1 mapping is decoupled. The cells between
the leaves of different branches have no complete statement, so the class of
the whole mapping stays unresolved. The note changes no language rule.

```mermaid
flowchart LR
  V[v0.7.0 DPs except DP9] --> B[Part B: identity, lifecycle]
  V --> D[Part D: field sources, key flags]
  V --> A[Part A: case, empty history, dispatch]
  B --> C[Part C: hotspot kinds, decision, evidence]
  D --> C
  A --> F[DP9: formatter order and IR sort keys]
  C --> F
```

The parts follow the same order for acceptance. Parts A, B, and D do not depend
on each other. Part C depends on Part B and Part D only for the lifecycle and
field attach targets and for two `concerns` values. Without them, Part C is
complete with the v0.7.0 attach targets.

RFC 0003 requires the decision records of Part C.
It adds a one-way answer link from a hotspot to a decision.
Establish decisions before their answer links, and repair links after a rename.
Part C remains complete without RFC 0003.

The recommended order of acceptance is Part A and Part B first, then Part C,
then Part D. Parts A and B give the tool the most value (T4 and T10) and remove
the most rule text from the skills. This is open decision 2 of the skill
design. Part D has the highest risk, because it adds a new reference form.

### 6.6 Composition

Section 4.1 gives the junctions of the validator. The new rules add no
feedback junction (F) to the language.

The skill design has one feedback loop. The review skills write requests, and
the skill that owns the part resolves them. With Part C, the language holds
this loop as data: a `request` hotspot that is open, then resolved. The loop
stops by the rule of the skill design: a review finds nothing new, or the
person accepts each open finding as debt. Part C records that acceptance as a
`decision` with `kind = "accepted_debt"`. The validator runs no loop.

#### Report dependencies

The comparison reports of section 4.5 have a separate design boundary.
Their proposed parent requirement, FRQ, is to expose disagreements without
changing valid declarations or preventing their IR.
The following child requirements derive from the selected report-only policy.

| FR | Acceptance criterion | DP |
| --- | --- | --- |
| FRQ1 | Flow edges retain their declared meaning when behavior or comparison policy changes. | DPQ1: explicit workflow edges, with no inferred edges from assertions |
| FRQ2 | Lifecycle and dispatch facts remain expressible when an edge is absent. | DPQ2: explicit behavior declarations, with no core rule for flow agreement |
| FRQ3 | A comparison reports disagreement between resolved declarations without rewriting them or preventing their IR. | DPQ3: a read-only comparison policy over the IR |

This matrix concerns changes to these controls, with element identities and
all other core rules held fixed.

| | DPQ1 | DPQ2 | DPQ3 |
| --- | --- | --- | --- |
| FRQ1 | X | 0 | 0 |
| FRQ2 | 0 | X | 0 |
| FRQ3 | X | X | X |

FRQ3 depends on both declaration controls because a changed edge or assertion
can change the disagreement that the comparison finds.
The zeros in the first two rows require read-only comparisons and no inferred
flow edges, status changes, or declaration rewrites.
The mapping is decoupled: establish DPQ1 and DPQ2, then apply DPQ3.
After either declaration changes, recompute the report.

The report owns only findings. It owns no model facts.
Its input is the IR, and its output identifies the compared declarations and
the disagreement. If core validation prevents the IR, the report cannot run.
This failure does not prove agreement.
The validator does not retry or repair declarations in response to findings.

This local matrix does not remove the shared core-validity gate.
For example, a broken evidence reference still prevents the whole IR.
The independence claims concern the stated outcomes, not partial output after
a core error.

### 6.7 Alternatives

Each row compares alternatives against the same FR.

| FR | Alternative | Assessment |
| --- | --- | --- |
| FRA1 | A free string for `case` | Rejected. A count needs a fixed set of values. |
| FRA1 | A `case` rule that requires matching steps, for example an `error` step for `refused_input` | Rejected. DPA1 then controls FR7 too, and a case edit can break the steps. |
| FRA2 | Accept zero `given` steps in view scenarios with no mark | Rejected. A forgotten `given` step then passes. The validator loses a v0.7.0 detection. |
| FRA3 | A scenario-level "issued nothing" flag | Rejected. It needs a step with no target, against the one-target rule (`EM302`). The command step states the same fact for each command. |
| FRA3 | An invented error, event, or empty list for "no dispatch" | Rejected. The gap report shows that each one states a different fact. |
| FRA3 | Require the command in the processor `to` list | Rejected for core validation. Preserve C5 and compare positive assertions in a separate report. Negative assertions can name commands without an edge. |
| FRB2 | `state` and `transition` inside `aggregate`, as the skill design proposes | Rejected. A bounded context then references workflow commands. A workflow rename then breaks the catalog, and the catalog no longer comes first in the design order. |
| FRB2 | One `transition` block, with `reason` that selects the invalid form | Rejected. A form that an attribute selects by presence gives the residual risk that RFC 0005 names. Two block kinds are explicit. |
| FRB2 | `from` and `to` on a transition | Rejected. These names mean flow edges in every other block. |
| FRB2 | A `kind = "start"` attribute on `state` | Rejected. `before = []` already states the start. One fact stays in one place. |
| FRC1 | An `evidence` block inside each element, as the skill design proposes | Rejected. It changes every element schema. A top-level record follows the `hotspot` pattern and can live in its own member file. |
| FRC2 | A decision that attaches to a hotspot | Rejected. RFC 0003 gives the hotspot a decision reference. A reverse link adds a dependency without adding an answer owner. |
| FRC2 | A decision that removes or lowers a judgment signal | Rejected. The decision then controls FR5 policy, and C7 fails. |
| FRC3 | A new `request` block kind | Rejected. It repeats `question`, `on`, `status`, and `EM406`. A `kind` value reuses them. |
| FRC3 | A rule of two or three `options` | Rejected. The count is a rule of how a skill talks to a person (section K9 of the skill design). The method contract owns it, not the language. |
| FRD1 | A `source` attribute on each field | Rejected. An event belongs to its context, and several workflows can record it. The source of an event field then has no single owner. The workflow owns its edges, so it owns the sources along them. |
| FRD1 | Equal types for every source and target | Rejected. A stated conversion can change types or units. Type equality cannot prove that units agree. |
| FRD1 | Top-level field references only | Rejected. The method explicitly traces subfields. Repeated `field` segments preserve exact lookup without row selection. |
| FRD1 | `mapping` strings | Rejected. The strings are unchecked, and they invite a formula language (constraint C3). |
| FRD1 | Infer the source from equal names | Rejected. RFC 0004 removed name inference. The gap report shows that equal names do not prove a source. |
| FRD2 | Infer a deduplication key from an external context | Rejected. The gap report warns against it. |

### 6.8 Information Axiom and Evidence Limits

No measured probabilities of success exist for these alternatives. This RFC
therefore gives no information content. A smaller syntax is not a lower
information content. The recommendations are provisional.

These measurements can separate the alternatives:

| ID | Measurement | Alternatives that it separates |
| --- | --- | --- |
| M1 | Two authors give a `case` to the same 30 scenarios. Count how often they agree. | The closed list of FRA1 against a shorter list |
| M2 | In real models, count view scenarios that lack a `given` step by mistake, and view scenarios that need an empty start. | The explicit mark of FRA2 against no mark |
| M3 | Run the skill evals of the skill design (plan H1) for the lifecycle, command, and scenario skills. Use the same prompts and the same models, with the lifecycle in HCL and in a separate file. Record the selection rate and the pass rate. | Part B against the current separate file |
| M4 | Give authors a model with field sources. Rename one field. Count the broken references that they find without a tool. | Part D with and without the safe rename report T8 |
| M5 | Ask readers to find the evidence of five elements, with top-level records and with nested blocks. Count correct answers and time. | The top-level record of FRC1 against nested evidence |

Measure the joint success of all FRs in each case. Do not add the separate
values unless the outcomes are independent. One wrong reference, for example,
can break a lifecycle and an evidence record together.

### 6.9 Change Scenarios

Each change varies one DP and names the FRs that change.

| Change | Predicted effect |
| --- | --- |
| Add `case` to a scenario (DPA1) | The IR of that scenario. `EM008` or `EM304` can appear on that scenario only. |
| Set `empty_history = true` on a view scenario with no `given` step (DPA2) | `EM301` disappears from that scenario. Nothing else changes. |
| Add `expect_no_dispatch` to a `then` command step (DPA3) | The meaning of that step. `EM305` can appear if another step states the opposite. |
| Set `identity` on an aggregate (DPB1) | `EM018` on each event of that aggregate without an identity field. Nothing else changes. |
| Rename a lifecycle state (DPB2) | `EM102` at each reference to the state, in the lifecycle and in records. No workflow, scenario, board, or chapter changes. |
| Rename a field that a field source names (DPD1 through DP1) | `EM102` at the field source and at each record on that field. |
| Rename a subfield under a list (DPD1 through DP1) | `EM102` at each old reference. Other paths with the same final name remain distinct. |
| Change only a conversion description (DPD1) | The stated rule and its IR text change. No type comparison, edge, scenario rule, or formula execution changes. |
| Remove a canonical edge that a field source uses (DP7) | `EM202` at the field source. |
| Change the kind of a hotspot (DPC3) | `hotspot_kind` in the IR. `EM406` and its severity do not change. |
| Add an accepted debt for `EM403` (DPC2) | A new IR record. `EM403` stays, with the same severity. |
| Edit a decision linked by a hotspot (DPC2) | The displayed answer changes. The decision ID, link, hotspot status, and `EM406` result stay unchanged. |
| Rename a decision (DPC2 through DP1) | `EM102` at each unrepaired evidence or hotspot reference, including resolution links under RFC 0003. |
| Move all records into a new member file (DP4) | Identical IR and diagnostic set. Only source locations change. |
| Change the profile (DP5) | Only `EM4xx` severities change. No new code is a judgment code. |

### 6.10 Coverage

| Need | FRs | Status |
| --- | --- | --- |
| N1 | FRA1 | Covered. The tool report T4 is outside the language. |
| N2 | FRA2, FRA3 | Covered. Dispatch-to-flow disagreement belongs to separate reports, not core validity. |
| N3 | FRB1, FRB2 | Covered. Lifecycle-to-flow disagreement belongs to separate reports, not core validity. |
| N4 | FRC1, FRC2, FRC3 with RFC 0003 | Covered. A decision owns each linked hotspot answer and its reason. |
| N5 | FRC3 | Covered. RFC 0003 adds the link from a request to the decision that owns its answer. |
| N6 | FRD1, FRD2 | Covered for top-level fields, nested fields, and fields inside list items. Runtime row matching and executable conversions are outside scope. |
| N7 | Constraints C2, C5, C7 | Covered. Section 6.4 shows the zeros. |

L11 and L12 have no FR in this RFC. Section 2.5 gives the reasons.

### 6.11 Decisions and Source Evidence

The language owner selected the policies for all nine items below.
The rules and acceptance cases in this RFC reflect those choices.
RFC 0003 reflects the selected decision link for hotspot answers.

The evidence comes from `emhcl-plugin/tmp/_source` and
`emhcl-plugin/tmp/_to_use`. These skills describe method practice, not language
requirements. Links name the source and line range used in this review.

#### 1. Lifecycle and flow

The method supports agreement between a transition and the declared flow.
The [state transition example][q-lifecycle] pairs each valid move with its
command and event. For example, it states
`ConfirmOrder → OrderConfirmed → State: Confirmed`.
The [design skill][q-design] also requires each command to state its success
events and rejection outcomes.

The language owner selected reports rather than core rejection.
Keep disagreement outside `EM017`, and retain the IR when no other core error
exists. Section 4.5 gives the report boundary.

FRB2 therefore remains independent of flow agreement.
The report itself depends on both the lifecycle and flow declarations.
Section 6.6 gives that decoupled mapping and its recomputation order.

#### 2. Dispatch and flow

The method supports agreement between an issued command and its processor's
outgoing flow. The [automation example][q-automation] says that
`Send Welcome Notification` issues `SendNotification`.
The [automation review][q-automation-review] also checks that each command
has its own automation as issuer.

The language owner selected reports rather than scenario rejection.
Constraint C5 still keeps scenario rules independent of edges.
A positive assertion without a matching edge can produce a report finding.
It does not prevent the IR.

The language owner also permits a negative assertion without an edge.
Such an assertion states that the command is not issued.
It does not claim that a possible dispatch path exists.
A report must not classify the absent edge as disagreement with that assertion.

#### 3. Field source types

Do not require equal types for every source relation.
The [translation skill][q-translation] explicitly identifies values that need
unit or format conversion. Its [worked example][q-conversion] maps integer
cents to a payment amount and a Unix timestamp to a domain timestamp.
This supports conversion, but it does not define a type compatibility rule.

The language owner selected sources for both copies and conversions.
Section 2.4.2 now permits a derivation with one input.
The conversion rule stays in `description`, without an executable formula or
a type equality rule.
Section 5.2 includes different types and units in the acceptance cases.
A type match alone cannot prove that the units agree.

#### 4. Subfield sources

Yes, the method needs sources that reach subfields.
The [information completeness rule][q-lineage] explicitly accepts a source
in the form `"<field>.<subfield>"`. This is direct evidence, not an inference
from the presence of nested data.

The language owner selected references through nested objects and list items.
Section 2.4.1 uses repeated `field` segments for exact lookup at each level.
A reference names a field definition, not an individual list row.
The form adds no indexes, row selectors, or joins.

Section 4.3 retains complete paths in the IR.
Section 5.2 covers renamed and unknown subfields, nested lists, and distinct
paths with the same final name.
FRD1 covers these paths without claiming executable row matching.

#### 5. A case for an empty start

An empty start is not `appear`.
The [scenario example][q-empty] separates an empty Todos view from the later
appearance of an item after `CustomerRegistered`.
The [coverage skill][q-coverage] names appearance, change, and disappearance
as projection behaviors, but gives no name to the starting state.

The language owner selected `empty_history` with no case for the empty start.
Both empty-start examples omit `case`.
The case list remains unchanged, and a report can count empty-history scenarios
separately.

Do not add a fourth case without changing K5 in the method contract.
This keeps the two controls independent: history selects the starting point,
while the case names a projection behavior.

#### 6. Several attach targets

The sources support a choice that explains several elements.
The [decision examples][q-decisions] include one code construct mapped to a
command and an event, and one choice that merges or splits elements.
The same source requires precise code references and links to the elements.

The language owner selected the existing decision scopes.
A decision names one target, one workflow, or the whole model.
It does not name an arbitrary subset of targets.
Section 2.3.3 keeps this boundary.

Evidence also retains one target per record, as already proposed.
Reuse `evidence_source` for shared source material.
Separate evidence records can retain different certainty values for different
targets without copying the source declaration.

#### 7. `creates_aggregate`

The sources support stream creation as a precondition and an outcome.
The [command example][q-create] states that `Stream Order:X does not exist yet`
before `CreateOrder`, which produces `OrderCreated`.
The [lifecycle example][q-lifecycle] represents the same start before Draft.

The reviewed sources do not define `creates_aggregate` across several possible
outcomes of one command.
The language owner selected capability: at least one successful outcome creates
a stream. Other successful outcomes can continue an existing stream.

Section 2.2.2 states this meaning without adding a core comparison rule.
A lifecycle is not required, and the language never infers its starting
transitions from the flag.
A separate report can compare the declarations when lifecycle detail exists.

#### 8. Decisions and RFC 0003

The sources do not require a second record for every answered question.
The [code analysis skill][q-answer] says,
"An answer from the person is a decision too, so record it when you apply it."
The [comment skill][q-comment] separately retains the comment identity when
it resolves the comment. It does not define a durable answer field.

The language owner selected a linked decision as the sole answer owner.
[RFC 0003](0003-hotspot-resolution.md) now defines
`hotspot.resolution = decision.<id>`, not literal answer text.
The decision owns `statement` and `reason`.
The hotspot owns its status and retains the link when it reopens.

This adds a reference dependency from hotspots to decisions.
Sections 6.3 and 6.5 put DPC2 before DPC3.
No decision points back to a hotspot, so the mapping stays decoupled.
Answer edits never infer closure. A broken link still prevents the IR through
the existing core-validity gate.

#### 9. Reports as signals

The language owner selected reports outside core validity and judgment signals.
The sources distinguish a process gate from a coverage guide.
The [automation skill][q-automation] declares a structural gate.
The [coverage skill][q-coverage] says that its number guides what to model next
and that it never changes slice status.

The [validation checklist][q-review] distinguishes automatic failures from
findings that need business context. It requires a final verdict, but does
not map findings to `.em.hcl` profiles or diagnostic severities.
These sources support reports, not one universal blocking threshold.

The strongest candidates for a later signal are explicit structural gaps,
such as a missing source edge or a missing scenario for a stated invalid
transition. A coverage percentage alone is not such a gap.
Its denominator needs a person to decide which business cases apply.
Before adding a signal, define draft-model treatment, exceptions, and profile
severities. Measure false positives on real models.
No source supplies success probabilities for an Information Axiom comparison.

[q-lifecycle]: ../../emhcl-plugin/tmp/_to_use/eventmodeling-designing-event-models/references/examples.md#L96-L117
[q-design]: ../../emhcl-plugin/tmp/_to_use/eventmodeling-designing-event-models/SKILL.md#L53-L59
[q-automation]: ../../emhcl-plugin/tmp/_to_use/eventmodeling-designing-automation-chains/SKILL.md#L20-L38
[q-automation-review]: ../../emhcl-plugin/tmp/_to_use/eventmodeling-designing-automation-chains/SKILL.md#L133-L141
[q-translation]: ../../emhcl-plugin/tmp/_to_use/eventmodeling-translating-external-events/SKILL.md#L42-L52
[q-conversion]: ../../emhcl-plugin/tmp/_to_use/eventmodeling-translating-external-events/references/examples.md#L43-L74
[q-lineage]: ../../emhcl-plugin/tmp/_to_use/eventmodeling-information-completeness/SKILL.md#L8-L19
[q-empty]: ../../emhcl-plugin/tmp/_to_use/eventmodeling-elaborating-scenarios/SKILL.md#L41-L64
[q-coverage]: ../../emhcl-plugin/tmp/_to_use/scenario-coverage/SKILL.md#L10-L39
[q-decisions]: ../../emhcl-plugin/tmp/_to_use/analyze-code-base/SKILL.md#L144-L175
[q-create]: ../../emhcl-plugin/tmp/_to_use/eventmodeling-identifying-inputs/references/examples.md#L230-L250
[q-answer]: ../../emhcl-plugin/tmp/_to_use/analyze-code-base/SKILL.md#L161-L175
[q-comment]: ../../emhcl-plugin/tmp/_source/handle-comment/SKILL.md#L73-L95
[q-review]: ../../emhcl-plugin/tmp/_to_use/eventmodeling-validating-event-models-checklist/SKILL.md#L94-L115

## Appendix A: Probes

Each probe used `bin/emhcl` in the working tree of the implementation
repository at commit `98432d3` (2026-11-03). The working tree had local
changes. `emhcl version` printed `emhcl dev`. The command was
`emhcl validate FILE`. Each input was a separate file. Probes Q0 to Q12 used a
base model with one `state_change`, one `state_view`, and one `automation`
with a to-do list. Probe Q13 used the example of section 5.1. The table omits
the `EM403` warning that the base model gives in every run.

| Probe | Change to the base model | Exit | Result |
| --- | --- | --- | --- |
| Q0 | None | 0 | Valid |
| Q1 | A `state_view` scenario with no `given` step | 1 | `EM301`: state_view scenarios must contain at least one given step. |
| Q2 | `case = "happy_path"` on a scenario | 1 | `EM000`: an argument named "case" is not expected here. |
| Q3 | `then { command = command.request_confirmation }` in an action form scenario with a processor | 1 | `EM303`: automation scenario then steps can use event or error. |
| Q4 | Q3 plus `expect_no_dispatch = true` | 1 | `EM000` for `expect_no_dispatch`, and `EM303` |
| Q5 | `identity = field_type.order_id` on an aggregate | 1 | `EM000`: an argument named "identity" is not expected here. |
| Q6 | A top-level `lifecycle` block | 1 | `EM000`: blocks of type "lifecycle" are not expected here. |
| Q7 | `kind = "assumption"` on a hotspot | 1 | `EM000` for `kind`, and `EM406` |
| Q8 | A top-level `evidence` block | 1 | `EM000`: blocks of type "evidence" are not expected here. |
| Q9 | `mapping = "checkout.order_id"` on a command field | 0 | Valid. The implementation accepts `mapping`, which the specification does not define. |
| Q10 | `hotspot.on = command.place_order.place_order.order_id` | 1 | `EM102` |
| Q11 | `hotspot.on = command.place_order.place_order.field.order_id` | 1 | `EM102` |
| Q12 | `hotspot.on = event.orders.order_placed.field.order_id` | 1 | `EM102` |
| Q13 | The example of section 5.1 without the new blocks and attributes, and without the scenarios `no_booking_yet`, `payment_becomes_deposit`, and `repeated_payment_is_ignored` | 0 | Valid, with one `EM403` warning and two `EM406` warnings. The full example gives `EM000`, `EM301`, and `EM303` only for the new constructs. |

## Appendix B: Evidence Conflicts

The sources disagree in these places. The RFC follows the normative
specification.

| Claim | Evidence | Effect on this RFC |
| --- | --- | --- |
| L1: "The spec forbids a field-source traversal." | The normative specification has no such rule. The sentence is in the agent skill reference `.agents/skills/event-modeling-hcl/references/language-v0.7.md` of the implementation, lines 308 and 309. It is guidance about v0.7.0, not a language rule. | Part D adds the traversal. Section 4.4 updates the skill reference. |
| L1: v0.7.0 has `generated = true`. | The specification does not define `generated`. The implementation schema accepts `generated`, `optional`, `pii`, `mapping`, and `schema` on fields (`internal/syntax/syntax.go`, lines 233 to 236). Probe Q9 shows that `mapping` passes. The RFC process says that an implementation must not add undocumented language behavior. | This RFC does not define these attributes. The language owners need a separate decision: specify them, or remove them from the implementation. |
| L10: "the validator can ask for a duplicate-delivery scenario". | Section K5 of the method contract (rule 13) says that repeated delivery is a technical case and never a scenario. The skill `translating-external-events` makes a duplicate rule for each external event. | Part D adds the flags only, with no scenario rule. The method contract must settle the conflict. |
| The axiomatic analysis of this repository is the base of section 6. | [`axiomatic-design-analysis.md`](../axiomatic-design-analysis.md) describes v0.4.0. RFC 0004 records the v0.5.0 design, and v0.6.0 and v0.7.0 keep it. | Section 6 uses the v0.7.0 FRs and DPs of RFC 0004, not those of the v0.4.0 analysis. |
