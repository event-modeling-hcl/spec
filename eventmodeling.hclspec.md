# Event Modeling HCL Specification v0.10.0

## Status and Scope

This is the normative specification for native Event Modeling HCL. A model is
one `.em.hcl` file or a folder of `.em.hcl` files. The upstream [Event Modeling
Specification](https://github.com/dilgerma/event-modeling-spec) remains the
domain reference.

v0.2.0 is a breaking revision from v0.1.0 that makes flow and State View
scenarios canonical, makes human-facing titles optional, adds stable diagnostics
and validation profiles, and defines a typed semantic model for downstream tools.

v0.3.0 is additive: a `field` `type` is optional and infers the same-named
`field_type`, and a `fields` list declares several typed fields at once. Every
v0.2.0 document remains valid.

v0.4.0 is additive: a model can be a folder of `.em.hcl` files (RFC 0002). Every
v0.3.0 document remains valid and keeps its meaning.

v0.5.0 is a breaking revision (RFC 0004). It gives each authoring concern its
own control: a `board` block sets the story order, chapters are membership
sets, every field states its type, titles are never derived, file layout has no
meaning, the `translation` keyword merges into `automation`, and the judgment
profile never decides whether tools receive a model. Migrate a v0.4.0 model
with `migrate` (see Compatibility).

v0.6.0 is additive (RFC 0005). An `automation` scenario without a `when` step
is a view form scenario: it states the content of a read model of that
automation after given events, for example a to-do list. Every v0.5.0 model
remains valid and keeps its meaning.

v0.7.0 (RFC 0006) defines a `screen` as the interface of the system at one
step and adds an optional screen `kind`, `"ui"` or `"api"`, so that an API
request or response is the issuer or the reader of a workflow. `api_endpoint`
is no longer a reason for a command under `EM404`. Core validity does not
change; one judgment signal does (see Compatibility).

v0.8.0 is additive (RFC 0007, Method Facts in the Model). It adds optional
facts that the method skills need: scenario cases, empty-history view
scenarios, dispatch assertions in automations, aggregate identity, lifecycles,
evidence and decision records, kinds of hotspots, field sources, and key flags
on fields. No new fact adds a flow edge, a board position, a chapter
membership, or a judgment signal. Every valid v0.7.0 model remains valid and
keeps its meaning.

v0.8.1 is a patch revision. `EM405` needs two or more scenarios in the model
(RFC 0009), and the typed IR holds the effective `status` of each hotspot. It
also states rules that already applied. Every valid v0.8.0 model remains valid
(see Compatibility).

v0.9.0 is additive (RFC 0011, Error Kinds). An error step can state an
`error_kind`, a stable name for the refusal, next to the reason that a person
reads. Every valid v0.8.1 model remains valid and keeps its meaning.

v0.10.0 is additive (RFC 0010, Parts). It adds a `part` block that groups
chapters. A part is a membership set, as a chapter is. It changes no story
order and no chapter. Every valid v0.9.0 model remains valid and keeps its
meaning.

```text
emhcl validate [--profile workshop|valid|strict] [--format text|json] <model.em.hcl | folder>
emhcl fmt [-w | --check] <model.em.hcl | folder>
emhcl migrate [-w] <model.em.hcl | folder>
```

## Language Principles

- A block kind is the concept; labels are lower-snake-case identity.
- Each concern has one explicit control. No control supplies a default for
  another concern.
- The `board` block is the only source of story order. Top-level block
  position, file names, chapters, and parts never order the model. Scenario steps,
  field declarations, and explicit reference lists keep their source order.
- Bounded contexts own events, aggregates, and field types. A context alone
  states whether its contracts come from outside the modeled system.
- Relationships are unquoted HCL traversals. Each flow edge has one canonical
  spelling.
- Unknown syntax, unresolved references, and wrong-kind references are errors.
- Uncertainty is a `hotspot`, not a weakened contract.

## Grammar

The grammar uses EBNF in the style of ISO/IEC 14977. `{ x }` is zero or more
`x`, `[ x ]` is an optional `x`, `|` is a choice, quoted text is literal, and
`(* ... *)` is a comment.

```text
document        = { catalog | story | workshop_item | stream_item | workflow }
catalog         = bounded_context | actor | team | system
story           = board
workshop_item   = chapter | part | hotspot | evidence_source | evidence | decision
stream_item     = lifecycle
workflow        = state_change | state_view | automation
board           = 'board' '{' 'workflows' '=' '[' [ workflow_ref { ',' workflow_ref } ] ']' '}'
bounded_context = 'bounded_context' id '{' { aggregate | field_type | event | attribute } '}'
workflow_child  = command | readmodel | screen | processor | screen_image | table | scenario | field_source
scenario        = 'scenario' id '{' { given | when | then | comment | attribute } '}'
field           = 'field' name '{' 'type' '=' type_ref { attribute | subfield } '}'
field_list      = 'fields' '=' '[' field_type_ref { ',' field_type_ref } ']'
subfield        = 'subfield' name '{' 'type' '=' type_ref { attribute | subfield } '}'
type_ref        = built_in_type_string | field_type_ref
field_source    = 'field_source' '{' { attribute } '}'
  (* required: inputs, target *)

lifecycle          = 'lifecycle' id '{' { lifecycle_attribute | state | transition | invalid_transition } '}'
  (* exactly one aggregate attribute; one or more state blocks *)
state              = 'state' id '{' { attribute } '}'
transition         = 'transition' id '{' { attribute } '}'
  (* required: before, after, command, events *)
invalid_transition = 'invalid_transition' id '{' { attribute } '}'
  (* required: before, command, reason *)
evidence_source    = 'evidence_source' id '{' { attribute } '}'
evidence           = 'evidence' id '{' { attribute } '}'
decision           = 'decision' id '{' { attribute } '}'
```

All labels are quoted HCL labels; `board` has no label. HCL comments are
non-semantic; use a `comment { description = ... }` block for a scenario note.
Section [Scenarios](#scenarios) refines `scenario` for each workflow kind.

## Model Files

A model path is either a file or a folder. Both use identical semantic rules.

- A folder model uses every regular file directly in the folder whose name ends
  in `.em.hcl` and does not start with `.`. A symlink to a file counts.
  Subfolders and other files are ignored. File discovery does not deduplicate
  declarations by physical file identity.
- A folder with no member file is error `EM001`.
- The model is the union of the top-level blocks of all files. References
  resolve across files, and every check runs on the whole model. Each file must
  parse on its own, and a syntax error names the file it is in.
- The same top-level ID in two files is error `EM002`. The ID spaces are those
  of a single document. The detail names the first declaration as
  `file:line:column`, where files are compared byte by byte. A block never
  spans files, so a `bounded_context` with its events, aggregates, and field
  types is declared in one file.
- File names select discovery and diagnostic locations, not model order.
  Moving whole blocks between member files, or renaming members, preserves the
  typed model and the set of diagnostic codes and severities. Only source
  locations change.
- `fmt` formats one file and never moves blocks between files.

The language has no `include` or `import` block, no subfolder membership, no
module or name space, and no way to split one block across files.

## Board

A model has exactly one top-level `board` block. A missing or repeated board is
error `EM015`, even when two lists match. Its one required attribute,
`workflows`, is a list of `workflow.<id>` traversals:

```hcl
board {
  workflows = [workflow.register_pet, workflow.pet_directory]
}
```

Each entry names an existing workflow. A repeated entry is error `EM016`. The
list may omit workflows, and it may be empty. The list is the complete story
sequence for diagrams and other story output; no fallback uses file names,
block positions, chapter lists, part lists, or IDs.

A workflow that the list omits is off-board. It is part of the model and passes
every rule. The typed IR lists it in an off-board set in byte order of workflow
IDs. No profile reports an off-board workflow. A tool may list off-board
workflows separately but must not insert them into the story sequence. Adding a
workflow therefore needs no board edit.

A board edit changes only the story sequence. It does not change edges,
scenarios, chapter membership, part membership, titles, or files. The loader never repairs the
list.

## References and Identity

References are HCL traversals, not strings. The three scopes are:

| Scope | Form | Example |
| --- | --- | --- |
| Domain/catalog | qualified, or local inside its context where allowed | `event.clinic.pet_registered`, `aggregate.pet` |
| Workflow-local | local element | `command.register_pet` |
| Workflow-qualified | globally attached workflow element | `command.register_pet.submit` |

Document-wide catalog references include `bounded_context.<id>`, `actor.<id>`,
`team.<id>`, `system.<id>`, and `workflow.<id>`. Events, aggregates, and field
types are qualified as `<kind>.<context>.<id>` outside their owning context.
The workflow-qualified form is used by the `on` attribute of a record
(`hotspot`, `evidence`, and `decision`). The board and chapters use
`workflow.<id>`. Only the `chapters` list of a part uses `chapter.<id>`.

Reference lists are native HCL lists:

```hcl
to = [event.clinic.pet_registered]
```

Interpolation, functions, variables, dynamic indexes, and computed references
are invalid. Resolution is an exact lookup: a reference never searches for a
name, and adding an unreferenced declaration never changes an existing
resolution. Renaming an identity requires updating every reference to it,
including board, chapter, and part entries.

### Lifecycle References

`state.<id>` resolves only inside the lifecycle that contains the reference.
Outside a lifecycle, the form `state.<id>` is `EM101`. A record names a part of
a lifecycle in the qualified forms `lifecycle.<id>`, `state.<lifecycle>.<id>`,
`transition.<lifecycle>.<id>`, and `invalid_transition.<lifecycle>.<id>`.

### Field References

A field reference is an element reference, then `.field.`, then a field name.
Each descent into a subfield adds `.field.` and its name.

| Form | Example |
| --- | --- |
| Event field | `event.booking.booking_opened.field.guest_name` |
| Field of a local workflow element | `command.open_booking.field.guest_name` |
| Field of a workflow-qualified element | `command.open_booking.open_booking.field.guest_name` |
| Nested field | `command.open_booking.field.address.field.city` |
| Field inside a list item | `command.open_booking.field.items.field.unit_price` |

The element reference has one of three forms: `event.<context>.<id>`, the local
form `<kind>.<id>`, or the workflow-qualified form `<kind>.<workflow>.<id>`.
The `<kind>` of a workflow element is `command`, `readmodel`, `screen`, or
`processor`. The count of segments separates the forms. The local form gives
an even count, and the two qualified forms give an odd count.

The first field name is the label of a `field` block of the element, or the
last segment of an entry of its `fields` list. Each later name is the label of
a `subfield` block of the preceding field or subfield. The lookup reads only
the `subfield` blocks of that field block. It does not read the subfields of a
`field_type` that the field names in `type`. A `fields` list entry has no
subfields. A name that the lookup does not find is `EM102`.

A reference names a field definition, not a runtime value. If an ancestor has
`cardinality = "List"`, the reference names the field definition inside each
list item. This also applies to lists inside other lists. The form has no index
and no row selector. An index or a splat step, for example `x[0]`, in a field
reference or in a record `on` is `EM101`. The form defines no matching of rows,
no join, and no executable mapping between lists.

The lookup is exact at every level. The literal segment `field` separates the
form from the other reference forms. A longer path extends only this form and
changes no other resolution.

Inside a `field_source`, an element of the same workflow uses the local form.
The workflow-qualified form is accepted only when it names the same workflow.
A workflow-qualified element of another workflow is `EM101`. A record `on`
uses the document-wide forms: workflow-qualified elements, qualified catalog
items, and qualified field references.

### Attach Targets

An attach target is the model part that a record names in its `on` attribute.
A record is a top-level block that describes the model and adds no behavior:
`hotspot`, `evidence`, or `decision`. The three records accept one set of
attach targets: a catalog item, a workflow, an owner, an actor, a
workflow-qualified element, and the forms in this table.

| Form | Records that accept it |
| --- | --- |
| `lifecycle.<id>`, `state.<lifecycle>.<id>`, `transition.<lifecycle>.<id>`, `invalid_transition.<lifecycle>.<id>` | `hotspot`, `evidence`, `decision` |
| A field reference | `hotspot`, `evidence`, `decision` |
| `decision.<id>` | `hotspot`, `evidence` |
| `hotspot.<id>` | `evidence` |

Each `on` names one attach target. If the root kind of an `on` is not an attach
target of that record, the reference is `EM101`. For example, `chapter.x` or
`part.x` on any record, `hotspot.x` on a hotspot or a decision, and `evidence.x` on
evidence are `EM101`. If the kind is accepted but the target is not declared,
the reference is `EM102`.

## Titles

`title` is optional for bounded contexts, aggregates, events, workflows,
workflow elements, tables, scenarios, actors, owners, chapters, parts, screen images,
lifecycles, states, transitions, invalid transitions, evidence sources,
evidence, and decisions. A title is a literal string. When omitted, the title
is absent: the typed model never derives one from the label, and the formatter
never writes one. A consumer shows the identity separately from the optional title. When a
title is absent it may show the identity, but it must not present that
identity as stored title text.
The literal empty string is a present title, not an omitted title. The IR must
preserve that distinction.

`readmodel.question`, `actor.auth_required`, hotspot `question`, board and
chapter `workflows`, part `chapters`, and the `type` of every `field_type`, `field`, and
`subfield` are required.

## Domain Catalog and Fields

`bounded_context` owns `aggregate`, `field_type`, and canonical `event` blocks.
An external context (`external = true`) owns contracts outside the modeled
system. `owner` references a bounded context, team, or system.

An event is a past-tense fact. It may declare `aggregate`,
`aggregate_dependencies`, fields, and presentation metadata. A field uses the
canonical block syntax:

```hcl
field "pet_id" {
  type         = field_type.clinic.pet_id
  id_attribute = true
}
```

Every `field` and `subfield` requires `type`, wherever it appears: in events,
workflow elements, tables, scenario steps, and nested subfields. The value is a
built-in type string or a `field_type` traversal: `field_type.<context>.<id>`,
or `field_type.<id>` for a field owned by that same bounded context. Both are
exact lookups. A missing or invalid type is error `EM009`. A `field_type`
declaration requires a built-in `type`.

A `fields` list is a shorthand for several typed fields at once:

```hcl
fields = [field_type.clinic.pet_id, field_type.clinic.pet_name]
```

Each entry adds one field named for the traversal's last segment and typed by
the traversal. The list takes no per-field overrides; use a `field` block for
those. When both appear, list entries come first, then `field` blocks in source
order. A name that repeats in the list, in the `field` blocks, or across the two
is `EM002`. The object form `fields = { ... }` is not supported.

Built-in types are `String`, `Boolean`, `Double`, `Decimal`, `Long`, `Custom`,
`Date`, `DateTime`, `UUID`, and `Int`. `cardinality` is `Single` or `List`;
field examples are native literals checked against their type (`EM010`).

### Aggregate Identity

`identity` is an optional attribute of `aggregate`. Its value is a `field_type`
traversal, in the local form `field_type.<id>` or in the qualified form
`field_type.<context>.<id>`. Another value is `EM101`. The identity is the
field type that names one stream of the aggregate. A stream is the history of
the events of one aggregate instance.

```hcl
aggregate "booking" {
  identity = field_type.booking_id
}
```

If an aggregate has an `identity`, each event that declares that aggregate in
`aggregate` must have at least one top-level field whose type is the identity
field type. A `field` block with that `type`, or a `fields` list entry with
that traversal, counts. A field with a built-in type string does not count,
even with the same name. A subfield does not count. An event without such a
field is `EM018`. An aggregate without `identity` has no such rule.

### Key Flags

`correlation_key` and `deduplication_key` are optional Boolean attributes of
`field` and `subfield` blocks, wherever these blocks appear, including scenario
steps and tables.

| Attribute | `true` states |
| --- | --- |
| `correlation_key` | The value links an outside fact to an entity of the modeled system. |
| `deduplication_key` | A second delivery with the same value records no new fact. |

A value that is not a Boolean is `EM007`. On a `field_type`, either flag is
`EM000` (an unsupported attribute). The flags add no other rule, no
diagnostic, and no scenario requirement. The validator never infers a flag
from a field name or from the `external` flag of a context.

## Lifecycle

A `lifecycle` is a top-level block. It states the states of the streams of one
aggregate and the transitions between them. A transition is one move of a
stream from one state to another state.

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

The forms in the table are the only accepted forms. Another form of
`aggregate`, `command`, or an `events` entry is `EM101`. For example, the local
form `aggregate.<id>` is `EM101` in a lifecycle.

```hcl
lifecycle "booking" {
  aggregate = aggregate.booking.booking

  state "open" {
    path = "main"
  }

  state "confirmed" {
    end  = true
    path = "main"
  }

  transition "confirm_booking" {
    command = command.confirm_booking.confirm_booking
    events  = [event.booking.booking_confirmed]
    before  = [state.open]
    after   = state.confirmed
  }
}
```

A `transition` states a valid move. The stream is in one of the `before`
states, and the command records the events. The stream then moves to the
`after` state. An `invalid_transition` states that the command is not valid in
each `before` state, for the given reason.

Lifecycle IDs have their own ID space. State IDs have one space inside each
lifecycle. Transition and invalid transition IDs share one space inside each
lifecycle. A duplicate is `EM002`.

The validator reports `EM017` when a lifecycle is not valid:

1. A second lifecycle names the same aggregate.
2. The lifecycle has no `state` block.
3. A transition has an empty `events` list, or an invalid transition has an
   empty `before` list.
4. One state and one command appear together in a transition and in an invalid
   transition.
5. A transition event declares an `aggregate` that is not the aggregate of the
   lifecycle. An event without `aggregate` does not cause `EM017`.

A lifecycle adds no flow edge, no scenario, no board position, and no chapter
membership. The validator does not compare a transition with the flow edges or
with the scenarios. A transition whose command does not flow to its events
stays valid.

On a command, `creates_aggregate = true` states that at least one successful
outcome creates a stream. Other successful outcomes can continue an existing
stream. The attribute does not require a lifecycle. The validator does not
compare the attribute with `before = []` and does not infer either
declaration from the other.

## Workflow Patterns and Canonical Flow

| Workflow | Behavioral blocks | Canonical edge spellings |
| --- | --- | --- |
| `state_change` | `screen`, `command` | `screen.to -> command`; `command.to -> event` |
| `state_view` | `readmodel`, `screen` | `event -> readmodel.from`; `readmodel.to -> screen` |
| `automation` | `readmodel`, `processor`, `command` | `event -> readmodel.from` or `processor.from`; `readmodel.to -> processor`; `processor.to -> command`; `command.to -> event` |

The reverse spellings are invalid: `command.from = [screen...]`,
`screen.from = [readmodel...]`, `processor.from = [readmodel...]`, and
`command.from = [processor...]`.

An `automation` may consume internal events, external events, or both. A
translation is an automation that consumes at least one event from an external
bounded context. The language has no `translation` keyword and no rule that
compares a workflow with the `external` flag. The typed IR marks every edge
whose source is a catalog event with the `external` value of that event's
context; a consumer that shows translation derives it from these marks.

A `screen` is the interface of the modeled system at one step of a workflow.
It shows what one actor sees or sends at that step. A page that offers
several actions is several screens, one for each action. The `kind` of a
screen states the form of the interface.

Commands, read models, screens, and processors may use semantic attributes
such as `aggregate`, `api_endpoint`, `external_trigger`, `triggers`, and
`service`. A read model additionally requires `question`; a screen can name an
`actor` and a `kind`.

`kind` is an optional attribute of `screen`. Its value is one of these strings:

| Value | Meaning |
| --- | --- |
| `"ui"` | A state of a user interface. A person uses it directly. |
| `"api"` | A request to an API, or a response from an API. A client program calls it. |

When `kind` is omitted, its effective value is `"ui"`. Any other string is
`EM008`, a value that is not a string is `EM007`, and `kind` on any block other
than `screen` is `EM000`. An API screen uses the same flow edges as a UI
screen: in a `state_change`, `screen.to -> command` is the request that a
client sends; in a `state_view`, `readmodel.to -> screen` is the response that
a client reads. `EM201` and `EM401` apply to both kinds.

`actor` on an API screen names the actor that calls the API: a person who uses
a client outside the model, or a partner system that makes the decision.
`api_endpoint` on an API screen is the address of the request or the response,
for example `"POST /pets"`. Both attributes stay optional, as on a UI screen.
On a command, `api_endpoint` records where the code receives the command; it
does not give the command a reason. The issuer of a command is the source of its
incoming flow edge: a `screen` of either kind, or a `processor`.

```hcl
state_change "register_pet" {
  screen "register_pet_request" {
    kind         = "api"
    api_endpoint = "POST /pets"
    actor        = actor.clinic_staff
    to           = [command.register_pet]
  }

  command "register_pet" {
    to = [event.clinic.pet_registered]
  }
}
```

A fact that another system reports, for example a payment webhook, is not an
API screen. Model it as an event of an `external = true` bounded context and
translate it with an `automation`. Work that the system starts without a caller
is a `processor`. The validator does not enforce this guidance.

Every workflow element — `screen`, `command`, `readmodel`, `processor` — plus
`table` blocks and scenario steps carry `field` blocks and the `fields` list
with the same syntax and semantics as an `event`.

`screen_image` and `table` are presentation blocks. A `screen_image` attaches a
rough wireframe or mockup to a workflow through its `url`; a `table` records
illustrative tabular or example data beside a workflow. Neither has flow edges
or changes the typed model's behavior.

## Field Sources

A `field_source` is an unlabeled block inside a workflow. It states that the
value of one field comes from other fields. A workflow can have zero or more.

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

The references use the local form for elements of the same workflow and the
qualified form for events (see [Field References](#field-references)).

The validator reports `EM202` when a field source is not valid:

1. The `inputs` list is empty.
2. The element of an input does not connect to the element of the target by
   one canonical edge of this workflow, from the input to the target.
3. The target is a field of an event or of a command, and `inputs` has more
   than one entry.
4. A second `field_source` in the same workflow has the same target. The
   comparison uses the resolved element and the field path, not the spelling.
   Two nested paths with the same last name under different parents are
   different targets.

If the target is a field of a read model, a screen, or a processor, `inputs`
has one or more entries. These rules also apply to subfields. The owning
element, not the nested path or the list item, selects the required canonical
edge.

The validator does not compare the types or units of the inputs and the
target. A source can describe an unchanged copy or a conversion. With one
input, the target can copy the input value or derive a value from it. With
several inputs, `description` states how the target derives from them. The
language stores the rule as prose and does not execute it. It has no formula
language.

```hcl
field_source {
  description = "Convert the item price from integer cents to a decimal currency amount."
  inputs      = [screen.checkout.field.items.field.unit_price_cents]
  target      = command.submit_order.field.items.field.unit_price
}
```

A field without a `field_source` has no stated source. The language never
infers a source from equal names. The same event can have different field
sources in each workflow that records it. A `field_source` adds no flow edge.
It changes no scenario rule and no other diagnostic.

## Scenarios

Scenarios stay beside the workflow they specify. Each step has exactly one
typed target; `error` is a literal string.

An `automation` scenario has one of two forms. A scenario with a `when` step is
an action form scenario: it states what follows when the processor or the
command acts. A scenario without a `when` step is a view form scenario: it
states the content of a read model of the same automation after the given
events. A view form scenario does not run the processor and does not issue a
command.

| Workflow | Given | When | Then | Cardinality |
| --- | --- | --- | --- | --- |
| state change | event | command | event or error | exactly one `when`, one or more `then` |
| state view | event | none | readmodel or error | one or more `given`, or zero `given` with `empty_history = true`, then zero `when` and one or more `then` |
| automation, action form | event or readmodel | processor or command | event or error, and also command when `when` is a processor | exactly one `when`, one or more `then` |
| automation, view form | event | none | readmodel of the same automation, or error | one or more `given`, or zero `given` with `empty_history = true`, then zero `when` and one or more `then` |

Scenario rules depend on the workflow keyword and the step target kind, not on
the workflow's edges. The productions below state the table in the notation of
section [Grammar](#grammar). Steps may appear in any order. The comments give
the step counts, which the notation cannot express for unordered steps.

```text
state_change_scenario = 'scenario' id '{' { sc_given | sc_when | sc_then | comment | attribute } '}'
  (* zero or more sc_given, exactly one sc_when, one or more sc_then *)
sc_given              = 'given' '{' event_target step_body '}'
sc_when               = 'when'  '{' command_target step_body '}'
sc_then               = 'then'  '{' ( event_target | error_target ) step_body '}'

state_view_scenario   = 'scenario' id '{' { sv_given | sv_then | comment | attribute } '}'
  (* one or more sv_given, or zero sv_given with empty_history = true;
     no when step; one or more sv_then *)
sv_given              = 'given' '{' event_target step_body '}'
sv_then               = 'then'  '{' ( readmodel_target | error_target ) step_body '}'

automation_scenario   = action_scenario | view_scenario
action_scenario       = 'scenario' id '{' { au_given | au_when | au_then | comment | attribute } '}'
  (* zero or more au_given, exactly one au_when, one or more au_then *)
view_scenario         = 'scenario' id '{' { av_given | av_then | comment | attribute } '}'
  (* one or more av_given, or zero av_given with empty_history = true;
     no when step; one or more av_then *)
au_given              = 'given' '{' ( event_target | readmodel_target ) step_body '}'
au_when               = 'when'  '{' ( processor_target | command_target ) step_body '}'
au_then               = 'then'  '{' ( event_target | error_target | command_target ) step_body '}'
  (* command_target only when au_when has a processor_target;
     the command belongs to the same automation *)
av_given              = 'given' '{' event_target step_body '}'
av_then               = 'then'  '{' ( readmodel_target | error_target ) step_body '}'
  (* the read model of av_then belongs to the same automation *)

event_target          = 'event' '=' event_ref
command_target        = 'command' '=' command_ref
readmodel_target      = 'readmodel' '=' readmodel_ref
processor_target      = 'processor' '=' processor_ref
error_target          = 'error' '=' string
step_body             = { attribute | field | field_list }
  (* a step sets exactly one target attribute *)
```

A State View describes `GIVEN event -> THEN read model`:

```hcl
scenario "pets_are_listed" {
  given { event = event.pet_management.pet_added }
  then  { readmodel = readmodel.pets }
}
```

The count of `when` steps selects the form of an `automation` scenario. With
one `when` step, the action form rules apply. With no `when` step, the view
form rules apply: a missing `given` is `EM301` unless `empty_history = true`,
and a `given` or `then` target that the view form does not allow is `EM303`. The
detail of that `EM303` names both forms, because the author may have forgotten
the `when` step of an action form scenario. With two or more `when` steps,
the scenario is `EM301`. A view form `then` step that names a read model of
another workflow, in the form `readmodel.<workflow>.<id>`, is `EM101`.
`expect_empty_list` on a view form `then` step states that the read model is
empty, as in a State View scenario.

An automation view form scenario specifies a to-do list:

```hcl
scenario "confirmed_order_leaves_the_list" {
  given { event = event.orders.order_placed }
  given { event = event.notifications.order_confirmation_requested }
  then {
    expect_empty_list = true
    readmodel         = readmodel.orders_needing_confirmation
  }
}
```

### Scenario Attributes

The scenario attributes are `title`, `description`, `case`, and
`empty_history`. The step attributes add `expect_no_dispatch` and `error_kind`
to the existing step attributes.

`case` is an optional attribute of `scenario`. It states the kind of business
rule that the scenario states. Its value is one string from a closed list. The
list has two groups, and the form of the scenario selects the group.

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

An unknown string is `EM008`. A value that is not a string is `EM007`. A value
from the wrong group for the scenario form is `EM304`. For example,
`case = "appear"` in a `state_change` scenario is `EM304`. When `case` is
omitted, the case is absent. The language never infers a case from the steps.
`case` never changes the step rules, and the validator does not compare the
case with the steps. For example, it does not require an `error` step in a
`refused_input` scenario.

`empty_history` is an optional Boolean attribute of a `state_view` scenario and
of an `automation` view form scenario. If `empty_history = true`, the scenario
states the read model before any event. It has no `given` step and one or more
`then` steps. A `given` step in such a scenario is `EM301`. If `empty_history`
is `false` or omitted, a view scenario without a `given` step is `EM301`.
`empty_history` on a `state_change` scenario or on an `automation` action form
scenario is `EM304`. The count of `when` steps still selects the form of an
`automation` scenario. `empty_history` does not select a form.

```hcl
scenario "no_booking_yet" {
  empty_history = true

  then {
    expect_empty_list = true
    readmodel         = readmodel.open_bookings
  }
}
```

### Dispatch Assertions

A dispatch is the issue of a command by a processor. A `then` command step is
a `then` step whose target is `command`. It is allowed only in an `automation`
action form scenario with exactly one `when` step that targets a processor.
The step states that the processor issues this command in the given
situation. Field blocks and a `fields` list on the step state the values of
the issued command. `expect_no_dispatch = true` on the step states that the
processor does not issue this command in the given situation.

```hcl
then {
  expect_no_dispatch = true
  command            = command.record_deposit
}
```

Rules:

1. The command is a command of the same automation. Write the local form
   `command.<id>`. A command of another workflow, in the form
   `command.<workflow>.<id>`, is `EM101`.
2. A `then` command step in another scenario, for example a `state_change`
   scenario, a `state_view` scenario, or an action form scenario whose `when`
   step targets a command, is `EM303`. The step gets only `EM303`, also when
   it has `expect_no_dispatch`.
3. `expect_no_dispatch` on a step that is not a `then` command step is
   `EM304`. A field block or a `fields` list on an `expect_no_dispatch` step is
   `EM304`.
4. If two `then` steps of one scenario name the same command, and only one of
   them has `expect_no_dispatch = true`, the scenario is `EM305`. The
   comparison uses the resolved command. `command.x` and
   `command.<workflow>.x` of the same automation are the same command.
5. A scenario can have `then` event steps, `then` error steps, and `then`
   command steps together.
6. The validator does not require that the processor `to` list names the
   command, for a dispatch or a no-dispatch assertion. A no-dispatch assertion
   can name a command with no edge from the processor. A tool must not infer a
   possible dispatch path from that assertion.

### Error Kinds

An error step is a step whose target is `error`. It states a refusal: the
system does not do what the scenario asked. `error` is the reason that a person
reads. `error_kind` is an optional attribute of the same step. It is a stable
name for the refusal, for software such as an API client, a test, or generated
code.

```hcl
then {
  error      = "The withdrawal exceeds the balance."
  error_kind = "insufficient_funds"
}
```

Rules:

1. The value is a string with the spelling of a label: lower snake case.
   Another string is `EM003`, also the empty string. A value that is not a
   string is `EM007`.
2. The list of values is open: each model selects its own names. When
   `error_kind` is omitted, the kind is absent. The language never infers it
   from the text, from the scenario ID, or from `case`.
3. `error_kind` is allowed in each scenario form that allows the target
   `error`. On a step with another legal target, it is `EM304`. It adds no
   `EM304` to a step that has `EM302` or `EM303`.
4. Equal values in the scenarios of one workflow name the same refusal, also
   when the texts differ. The language gives no meaning to equal values in
   different workflows.
5. The validator does not compare the value with the text, with `case`, with
   another step, or with a lifecycle. The attribute changes no step rule.

An `invalid_transition` has no `error_kind`. Its stable name is its ID. The
language states no link between an invalid transition and an error step.

## Semantic and Presentation Attributes

The source syntax is unchanged, but the typed IR separates meaning from
presentation. The semantic attributes of catalog and workflow elements are
`description`, `aggregate`, `aggregate_dependencies`, `api_endpoint`, `service`,
`creates_aggregate`, `external_trigger`, `triggers`, `question`, `actor`, and
`kind`, with `id_attribute` and `technical_attribute` on a field. This list is
closed. The attributes that v0.8.0 and v0.9.0 add have their own sections. No
rule changes a stated value. An omitted optional attribute of the list has no inferred value;
only an omitted screen `kind` has an effective value, `"ui"`.

Presentation attributes are `group_id`, `tags`, `sketched`, `prototype`,
`list_element`, and screen-image `url`. An edit of a presentation attribute or
of a `table` changes no edge, scenario, semantic field, or judgment signal.

The vocabulary intentionally retains `aggregate_dependencies`,
`technical_attribute`, `id_attribute`, and `external_trigger`: they carry
contract, field, or triggering meaning that cannot reliably be inferred.

## Workshop Notation

`actor`, `team`, and `system` provide reusable ownership and persona records.

`chapter` names a group of workflows. Its required `workflows` list is
non-empty (`EM005`), and each entry names an existing workflow. The list is a
set: its order has no meaning, and a repeated entry is error `EM002`. A
workflow belongs to at most one chapter (`EM014`) and may belong to none
without a diagnostic. Chapters may live in any member file. A chapter may
contain off-board workflows. Chapters never change the board, and the board
never changes chapters. A grouped view may filter the board sequence by chapter
membership; it cannot replace the board sequence.

`part` names a group of chapters, so that a reader can follow a model with many
chapters. Its required `chapters` list is non-empty (`EM005`), and each entry is
a `chapter.<id>` traversal that names an existing chapter. The list is a set:
its order has no meaning, and a repeated entry is error `EM002`. A chapter
belongs to at most one part (`EM019`) and may belong to none without a
diagnostic. Parts do not nest. Parts may live in any member file. Parts never
change the board or a chapter, and neither of them changes a part.

```hcl
part "care" {
  title    = "Care"
  chapters = [chapter.booking, chapter.treatment]
}
```

A grouped view may show the chapters under their parts. If it puts parts or
chapters in story order, it takes the order from the board. A chapter comes at
the position of its first board workflow, and a part comes at the position of
its first chapter. A view must not take an order from a `chapters` list or from
the position of a block.

`hotspot` records an open or resolved question. Its `on` names one attach
target (see [Attach Targets](#attach-targets)).

Workflow status is `created`, `planned`, `assigned`, `in_progress`, `review`,
`blocked`, `done`, or `informational`; hotspot status is `open` or `resolved`.

Hotspot `status` is optional. Its effective value is `open` when omitted.
An open hotspot emits judgment signal `EM406`; a resolved hotspot does not.
Changing status does not change the hotspot's question or attachment.
Keep resolved hotspots when they preserve useful workshop information.

RFC 0003 proposes a `resolution` reference to a decision that owns the answer.
It depends on the decision records that v0.8.0 defines. `resolution` is not
part of v0.10.0.
See [Hotspot Resolution](rfcs/0003-hotspot-resolution.md) for the proposal.

### Kinds of Hotspots

A `hotspot` has four optional attributes for its kind:

| Attribute | Value |
| --- | --- |
| `kind` | `"question"`, `"assumption"`, or `"request"`. The effective value is `"question"` when omitted. |
| `category` | `"action"`, `"data"`, `"next"`, `"rule"`, `"example"`, `"view"`, `"who"`, or `"time"` |
| `options` | list of non-empty literal strings: the answers that the author offers |
| `concerns` | the model part that a request concerns |

| Kind | Meaning | Text of `question` |
| --- | --- | --- |
| `"question"` | Information is missing. | The question to a person. |
| `"assumption"` | The author filled a gap. A person must confirm it. | The assumption, as a question to confirm. |
| `"request"` | A change is necessary in another part of the model. | The change, as a question to the owner of that part. |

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
`"field_source"`.

An unknown `kind`, `category`, or `concerns` value is `EM008`. If the effective
kind is `"request"`, `concerns` is required, and a missing `concerns` is
`EM000`. `concerns` on another kind is `EM000`. The language sets no count for
`options`. The effective `status` alone controls `EM406`. `kind`, `category`,
`options`, and `concerns` never change `EM406` or its severity.

```hcl
hotspot "refund_rule" {
  kind     = "assumption"
  category = "rule"
  question = "Does the guest lose the deposit after a cancellation?"
  options  = ["The guest loses the deposit.", "The guest gets the deposit back."]
  on       = command.cancel_booking.cancel_booking
}
```

### Evidence

An `evidence_source` is a top-level block. It names one place that evidence
comes from.

| Attribute | Required | Value |
| --- | --- | --- |
| `kind` | yes | `"document"`, `"code"`, `"application"`, or `"person"` |
| `location` | no | literal string, for example a file path, a URL, a code root, or the role of a person |
| `title`, `description` | no | literal strings |

An `evidence` is a top-level record. It states that one source supports one
attach target.

| Attribute | Required | Value |
| --- | --- | --- |
| `on` | yes | one attach target |
| `source` | for `"stated"` and `"implied"` | `evidence_source.<id>` |
| `certainty` | yes | `"stated"`, `"implied"`, or `"assumed"` |
| `location` | no | literal string inside the source, for example a section and a page, or a path and a line |
| `title`, `description` | no | literal strings |

| Certainty | Meaning |
| --- | --- |
| `"stated"` | The source says it clearly. |
| `"implied"` | It follows from the source. |
| `"assumed"` | No source gives it. The author filled the gap. |

An unknown `kind` or `certainty` is `EM008`. An `evidence` record with
`"stated"` or `"implied"` and no `source` is `EM000`. An `"assumed"` record can
omit `source`. If it names a source, that source is the place next to the gap.
Several `evidence` records can attach to one target. An `evidence` record never
changes validity, severity, or another model fact.

```hcl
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
```

### Decision

A `decision` is a top-level record. It states one choice that shapes the
model, and its reason.

| Attribute | Required | Value |
| --- | --- | --- |
| `statement` | yes | non-empty literal string |
| `reason` | yes | non-empty literal string |
| `kind` | no | `"choice"` or `"accepted_debt"`. The effective value is `"choice"` when omitted. |
| `signal` | no | one judgment code from `"EM401"` to `"EM406"`. Only with `kind = "accepted_debt"`. |
| `on` | no | one attach target. When omitted, the decision is about the whole model. |
| `title`, `description` | no | literal strings |

An unknown `kind` or `signal` value is `EM008`. `signal` on a decision whose
effective kind is `"choice"` is `EM000`. A decision whose `on` names a hotspot
is `EM101`. A decision never changes a diagnostic. A decision with
`signal = "EM403"` does not remove `EM403` and does not change its severity. A
tool can show the decision next to the signal. Each decision keeps one
statement and one reason. For a choice that affects a workflow, `on` can name
that workflow. The language has no list of targets for a decision.

```hcl
decision "one_open_bookings_list" {
  kind      = "accepted_debt"
  signal    = "EM403"
  statement = "The open bookings list reads two events."
  reason    = "The guest sees one list. A split gives two lists with one purpose."
  on        = readmodel.open_bookings.open_bookings
}
```

### Rules for Records

`evidence_source`, `evidence`, and `decision` each have their own ID space. A
duplicate is `EM002`. A text value that this section or the
[Lifecycle](#lifecycle) section requires to be non-empty is `EM007` when it is
empty or holds only whitespace. The rule applies to the `reason` of an invalid
transition and of a decision, to `statement`, and to each string of `options`.
Records have no order meaning, and they can live in any member file.

## Diagnostics and Profiles

Diagnostics have stable `EMxxx` codes: `EM0xx` structural, `EM1xx` reference
resolution, `EM2xx` flow, `EM3xx` scenarios, and `EM4xx` modeling judgment.
The CLI prints `file:line:column: Severity EMxxx: Summary: Detail`. A
diagnostic that points at source names the file of that source. In a folder
model the file name is the folder path joined with the file name.

Codes `EM000` to `EM305` are core diagnostics: they are errors in every
profile, and any of them prevents the typed IR. Codes `EM401` to `EM406` are
judgment signals: core rules emit them without a severity, and the selected
profile assigns one.

| Code | Kind | Condition |
| --- | --- | --- |
| `EM000` | core | HCL syntax or schema error before Event Modeling validation, including an unsupported block such as `translation`, an unsupported attribute, or a missing required attribute. |
| `EM001` | core | A model file cannot be read, or a folder has no member file. |
| `EM002` | core | A duplicate identity, a repeated field name, or a repeated entry in one chapter or in one part. |
| `EM003` | core | A label or an `error_kind` value is not lower snake case. |
| `EM004` | core | A block is not allowed in its workflow kind. |
| `EM005` | core | A chapter lists no workflow, or a part lists no chapter. |
| `EM007` | core | An attribute value has the wrong kind, or a text value that the language requires to be non-empty is empty or holds only whitespace. |
| `EM008` | core | An enum attribute has an unknown value. |
| `EM009` | core | A field or subfield has no type or an invalid type, or a `field_type` has no built-in type. |
| `EM010` | core | An example does not match its field type or cardinality. |
| `EM014` | core | A workflow is in several chapters. |
| `EM015` | core | The model has no `board` block, or more than one. |
| `EM016` | core | The board lists a workflow more than once. |
| `EM017` | core | A lifecycle is not valid: a second lifecycle for one aggregate, no state, an empty required list, one state and command pair that is both valid and invalid, or a transition event of another aggregate. |
| `EM018` | core | An event of an aggregate with an `identity` has no field of the identity type. |
| `EM019` | core | A chapter is in several parts. |
| `EM101` | core | A reference has the wrong form or targets the wrong kind. This includes `state.<id>` outside a lifecycle, a `then` command of another workflow, an `identity` that is not a `field_type` traversal, an index or a splat step in a field reference, and a record `on` that names a target kind that the record does not accept. |
| `EM102` | core | A reference names no declared element. |
| `EM201` | core | A flow edge uses a non-canonical spelling or a target kind the pattern does not allow. |
| `EM202` | core | A field source is not valid: an empty `inputs` list, an input that does not reach the target along one canonical edge of the workflow, an event or command field with more than one input, or a second field source with the same target. |
| `EM301` | core | A scenario has the wrong number of `given`, `when`, or `then` steps for its pattern or, in an `automation`, for its form. This includes a view scenario with `empty_history = true` and a `given` step. |
| `EM302` | core | A scenario step does not set exactly one target. |
| `EM303` | core | A scenario step target kind is not allowed for its pattern, form, and step. A `then` command is allowed only in an `automation` action form scenario whose `when` step targets a processor. |
| `EM304` | core | A scenario attribute or a step attribute does not fit the pattern or the form of its scenario, or the target of its step: `case`, `empty_history`, `expect_no_dispatch`, or `error_kind`. |
| `EM305` | core | A scenario states that the processor issues a command and also that it does not issue it. |
| `EM401` | judgment | Bed: a screen of either kind connects to two or more commands. |
| `EM402` | judgment | Left chair: a command emits two or more events. |
| `EM403` | judgment | Right chair: a read model consumes two or more events. |
| `EM404` | judgment | A command has no reason: no incoming flow and no `external_trigger = true`. |
| `EM405` | judgment | Shelf: with two or more workflows and two or more scenarios, one workflow holds every scenario and the others hold none. A view form scenario counts like each other scenario. |
| `EM406` | judgment | A hotspot is open. |

`EM006`, `EM011`, `EM012`, `EM013`, and `EM407` are retired and are never
reassigned.

| Profile | `EM401`–`EM403`, `EM405` | `EM404`, `EM406` |
| --- | --- | --- |
| `workshop` | info | info |
| `valid` (default) | warning | warning |
| `strict` | warning | error |

The result of a load contains two separate facts: core validity and policy
acceptance. A judgment signal with error severity rejects policy; it is not a
core failure. `validate` exits unsuccessfully on either. A tool that renders or
exports still receives the typed IR when only policy rejects, and it reports
the rejection separately.

## Typed IR and Formatting

Validation remains the diagnostic boundary because HCL carries precise source
ranges. A conforming loader runs the core rules first and decodes every model
without core errors into a normalized typed IR, whatever the profile. The IR
holds literal titles (absent when omitted), semantic and presentation fields,
the board sequence, the off-board set, scenarios, and one `Edges` list whose
entries always run source to target. An edge whose source is a catalog event
carries the `external` value of that event's context. Downstream tools consume
this model rather than raw HCL. A loader never publishes a partial model and
never substitutes the result of an earlier load.

The IR `Workflows` list holds the board sequence followed by the off-board
workflows in byte order of their IDs; the board and off-board sets are also
available as ID lists. Downstream story output follows the board sequence.
Actors, owners, contexts and their aggregates, field types, and events,
chapters, parts, hotspots, workflow elements, tables, screen images, and
scenarios are in byte order of their qualified IDs. Chapter membership is in
workflow ID order, and part membership is in chapter ID order. Fields, scenario steps, and explicit reference lists keep source order.
The IR therefore does not depend on file names or block placement. The IR has
no field for the scenario form. A consumer derives it: an `automation` scenario
without a `when` step is a view form scenario.

Each screen element holds its effective kind, `"ui"` or `"api"`, in the
semantic field `screen_kind`. The key is not `kind`, because the element
already uses `kind` for its block kind. Other elements have no `screen_kind`.
A change of a screen's kind is a change of that screen.

v0.8.0 adds these IR fields. The JSON keys are exact.

| IR owner | New fields |
| --- | --- |
| Scenario | `case` (omitted when absent), `empty_history` (omitted when false) |
| Scenario step | `target: "command"` with `ref` as written, `expect_no_dispatch` |
| Aggregate | `identity`: the qualified ID `field_type.<context>.<id>` |
| Model | `lifecycles`, `evidence_sources`, `evidence`, `decisions`, each in byte order of IDs |
| Lifecycle | `id`, `title`, `title_present`, `description`, `aggregate`, `states`, `transitions`, `invalid_transitions` |
| State | `id`, `title`, `title_present`, `description`, `end`, `path` |
| Transition | `id`, `title`, `title_present`, `description`, `command`, `events`, `before`, `after` |
| Invalid transition | `id`, `title`, `title_present`, `description`, `command`, `reason`, `before` |
| Evidence source | `id`, `title`, `title_present`, `description`, `source_kind`, `location` |
| Evidence | `id`, `title`, `title_present`, `description`, `certainty`, `location`, `source`, `on` |
| Decision | `id`, `title`, `title_present`, `description`, `decision_kind` (effective, `"choice"` when omitted), `signal`, `statement`, `reason`, `on` |
| Hotspot | `hotspot_kind` (effective, `"question"` when omitted), `category`, `options`, `concerns` |
| Workflow | `field_sources`, in byte order of the target reference text. Each has `description`, `inputs`, and `target`. |
| Field and subfield | `correlation_key`, `deduplication_key` |

The states, transitions, and invalid transitions of a lifecycle are in byte
order of their IDs. The `events` and `before` lists of a transition, the
`options` of a hotspot, and the `inputs` of a field source keep source order.
`before` and `after` hold the state references as written, in the form
`state.<id>`. The keys `hotspot_kind`, `source_kind`, and `decision_kind` are
not `kind`, because the IR already uses `kind` for the block kind.

The `status` of a hotspot in the IR is its effective status: `"open"` when the
source omits it. The formatter never adds it to the source.

v0.9.0 adds the field `error_kind` to a scenario step. It holds the value as
written, and it is omitted when the source omits it. It has no effective value.

v0.10.0 adds one IR field: the model holds `parts`. Each part has `id`, `title`,
`title_present`, `description`, and `chapters`.

A field reference in the IR is an object:

```json
{ "reference": "command.open_booking.field.guest_name", "element": "command.open_booking.open_booking", "path": ["guest_name"] }
```

`reference` is the text as written. `element` is the qualified element ID. The
qualified ID of a local element is `<kind>.<workflow>.<id>`. `path` holds the
field names in order, from the top-level field to the last subfield. List
ancestors stay field definitions, not selected rows. Two different nested
paths stay different in the IR.

No new fact enters the `Edges` list. The names `before` and `after` differ from
`from` and `to` on purpose, so that no reader takes them for flow edges.

A tool can compare declarations in reports outside `validate`, for example a
lifecycle with the flow edges. Such a report reads the IR, adds no core error
and no judgment signal, and does not prevent the IR.

`fmt` formats one file. It canonicalizes whitespace and attribute order while
preserving block and scenario order, list order, and traversal expressions. Its
attribute order is metadata, ownership/status, semantic configuration, the
`fields` list, relationships (`from`, `to`), then nested blocks. In the
semantic configuration group, a screen `kind` sorts first. The formatter never
adds or removes `kind`. It never adds titles or types and never expands the
`fields` list. Formatting is idempotent. If the file has a syntax error, `fmt`
reports it and does not overwrite the file.

The formatter places the attributes of v0.8.0 as follows:

| Block | Attribute order |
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
| `hotspot` | semantic configuration: `kind`, `category`, `question`, `options`, then `concerns`. Relationships: `on`. |
| `field_source` | metadata: `description`. Relationships: `inputs`, then `target`. |
| `field`, `subfield` | `correlation_key`, then `deduplication_key`, directly after `id_attribute` |

The formatter never adds or removes one of these attributes, never writes an
effective value, and keeps the order of every list. A v0.7.0 file keeps the
same output.

In a scenario step, `error_kind` comes directly after `error`. The formatter
never adds, removes, or rewrites it.

The attribute order of a `part` is metadata (`title`, `description`), then
`chapters`.

## Compatibility

v0.2 rejects reverse flow forms and `query`, and State View scenarios now need
at least one event `given` and no `when`. Migrate a v0.1 document as one
complete document: normalize labels; move contracts into bounded contexts;
replace generic slices and string relationships with native workflow blocks and
typed traversals; replace legacy specifications with workflow-local scenarios;
write canonical flow forms; and remove redundant titles. Format and validate
the result with the implementation CLI.

v0.3.0 adds only optional syntax; no v0.2.0 document needs changes.

v0.4.0 adds only folder models; no v0.3.0 document needs changes.

v0.5.0 is breaking. A v0.4.0 model does not load under v0.5.0 rules, and a
loader selects one language revision for the whole model. `migrate` reads a
v0.4.0-valid model and rewrites it without changing its meaning:

1. It adds one `board` block that lists every workflow in the v0.4.0 effective
   order, at the start of the file, or of the byte-first member of a folder.
2. It writes the v0.4.0 resolved type of every typeless field and subfield as a
   qualified traversal.
3. It writes every v0.4.0 derived title as an explicit `title`.
4. It keeps chapter lists as written; their order no longer has meaning.
5. It rewrites every `translation` block as `automation`. The old rules
   guarantee that each former translation keeps at least one external edge.

`migrate` stops with diagnostics, and writes nothing, when the input does not
parse, already has a board, has a typeless field that v0.4.0 could not resolve
uniquely, violates the v0.4.0 translation rules, or violates the old chapter
rules (one-file contiguous source order and one chapter file per folder).
It validates its output under the current rules. Without `-w` it prints the result;
with `-w` it rewrites the changed files. `EM006`, `EM011`, `EM012`, `EM013`,
and `EM407` disappear from v0.5.0 validation, but migration still rejects
inputs that violate v0.4.0 core rules.

v0.6.0 adds only the view form for `automation` scenarios; no v0.5.0 model
needs changes. Every valid v0.5.0 automation scenario has exactly one `when`
step, so it is an action form scenario with unchanged rules. A v0.5.0
implementation rejects a view form scenario with `EM301` and `EM303`. Do not
write one until the implementation supports v0.6.0.

v0.7.0 keeps core validity: a v0.6.0 model without core errors has no core
errors under v0.7.0, and a screen without `kind` keeps its meaning. One
judgment signal changes. A command whose only reason is `api_endpoint` now
gets `EM404`: a warning in the `valid` profile and an error in the `strict`
profile. To migrate such a command, add an API screen that names the actor,
carries the route, and flows to the command. A tool must not add the screen,
because it cannot know the actor. A v0.6.0 implementation rejects `kind` with
`EM000`. Do not write it until the implementation supports v0.7.0.

v0.8.0 is additive. Every valid v0.7.0 model stays valid, keeps its meaning,
and keeps its set of diagnostic codes and severities:

1. Each new attribute, block, and target is `EM000`, `EM301`, `EM303`, or
   `EM102` in v0.7.0. Thus, no valid v0.7.0 model contains one.
2. Each new rule applies only to new syntax. `EM017` needs a `lifecycle`.
   `EM018` needs an `identity`. `EM202` needs a `field_source`. `EM304` and
   `EM305` need a new attribute or a `then` command step.
3. The profile table does not change.
4. The IR of a v0.7.0 model gets new fields that are absent or empty. The one
   exception is the effective `hotspot_kind`, which is `"question"` for every
   v0.7.0 hotspot. No existing IR field changes.
5. `fmt` gives the same text for every v0.7.0 file.

No migration is necessary, and `migrate` does not change. A v0.7.0
implementation rejects the new syntax. Do not write it until the
implementation supports v0.8.0. Authors can move facts from `description`, a
scenario `comment`, or files next to the model into the new blocks. A tool must
not do this automatically, because prose does not separate facts reliably.

v0.8.1 changes no core validity, adds no syntax, and needs no migration. `fmt`
gives the same text for every v0.8.0 file. Two results change:

1. `EM405` needs two or more scenarios in the model (RFC 0009). A v0.8.0 model
   with exactly one scenario can lose that signal.
2. The IR `status` of a hotspot that omits it is `"open"`. The v0.8.0 text did
   not state a value. A tool that reads an absent `status` as open gives the
   same result.

v0.9.0 adds only the optional step attribute `error_kind` (RFC 0011). In v0.8.1
it is an unsupported attribute (`EM000`), so no valid v0.8.1 model contains it.
Every valid v0.8.1 model stays valid, keeps its meaning, and keeps its set of
diagnostic codes and severities. Its IR does not change, and `fmt` gives the
same text. No migration is necessary, and `migrate` does not change. Do not
write `error_kind` until the implementation supports v0.9.0. Authors can move a
name from a prefix in the `error` text into `error_kind`. A tool must not do
this automatically, because a colon in a sentence does not prove a prefix.

v0.10.0 is additive. Every valid v0.9.0 model stays valid, keeps its meaning, and
keeps its set of diagnostic codes and severities. A `part` block is `EM000` in
v0.9.0, so no valid v0.9.0 model contains one. `EM019` and the new conditions
of `EM002` and `EM005` apply only to parts. The profile table does not change.
`fmt` gives the same text for every v0.9.0 file. No migration is necessary, and
`migrate` does not change. A v0.9.0 implementation rejects `part`. Do not write
it until the implementation supports v0.10.0.

This language does not define cross-folder references, modules, JSON
conversion, context maps, or inferred causality.
