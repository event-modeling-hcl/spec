# Event Modeling + `.em.hcl`
## A practice-first field guide for learning Event Modeling while authoring executable-looking models

> **Target:** after working through this guide, you should be able to run an Event Modeling conversation, identify the four slice patterns, encode the result as a valid `.em.hcl` document, and turn each important slice into precise pattern-specific scenarios (Given/When/Then for State Change; Given/Then for State View).
>
> **Normative language version:** Event Modeling HCL Specification **v0.10.0**.

---

## 0. How to use this guide

Do **not** read this like normal documentation.

Use this loop instead:

1. **Predict** — answer the prompt before looking at the example.
2. **Retrieve** — write the concept or HCL shape from memory.
3. **Compare** — inspect the worked example.
4. **Explain** — say why each block and reference exists.
5. **Produce** — change the example or build a neighboring one.
6. **Validate** — run the HCL validator.
7. **Revisit later** — repeat after a delay instead of rereading immediately.

This structure deliberately uses several learning effects supported by research:

- **Retrieval practice:** actively recalling information usually produces better long-term retention than simply rereading it.
- **Spacing:** revisiting material across separated sessions is generally better for durable retention than massing the same practice into one sitting.
- **Interleaving:** mixing similar-but-different problem types helps you learn to discriminate between them. This is especially useful here because State Change, State View, Automation, and Translation look related but encode different causal structures.
- **Worked examples + fading:** first study a correct example, then complete a partially specified example, then create one independently.
- **Self-explanation:** explain *why* a model is valid, not merely *what* it contains.

A retrieval-practice study with fMRI evidence also found stronger engagement of regions associated with successful retrieval and semantic processing after retrieval practice across cognitive-ability groups. The practical recommendation here, however, rests mainly on the larger behavioral learning literature rather than on a simplistic "brain hack" claim.

### Suggested spaced schedule

This is a practical schedule, not a magic formula:

- **Session 1:** work through Sections 1-5.
- **Next day:** do the retrieval drill in Section 6 without rereading first.
- **~3 days later:** complete the faded HCL exercises.
- **~1 week later:** build the capstone from a blank file.
- **~2 weeks later:** rebuild one slice from memory and explain every reference aloud.

If you can reconstruct the model after forgetting some of it, that retrieval effort is useful practice.

### Current schema changes to memorize

If you learned an earlier draft, retrieve these differences before continuing:

1. **One edge, one canonical spelling.** Workflow-local sources use `to`; catalog Events are consumed through the receiver's `from`. Reverse spellings are invalid.
2. **State View scenarios are GIVEN -> THEN.** They have one or more Event `given` steps, **no `when`**, and one or more Read Model / Error `then` steps. There is no `query` concept. Since v0.8.0, `empty_history = true` states a view before any event, with no `given` step.
3. **Titles are optional and never derived.** When you omit `title`, the title is absent. Tools show the label as the identity. Write `title` only when you want human wording.
4. **Validation has profiles and stable diagnostics.** Use `workshop`, `valid` (default), or `strict`; diagnostics use stable `EMxxx` codes. A profile never stops tools from receiving a model that has no core error.
5. **Formatting and the typed IR are first-class.** `fmt` canonicalizes source presentation, while downstream tools consume the validated typed model rather than raw HCL.
6. **The `board` block sets the story order.** Every model has exactly one `board { workflows = [...] }`. File names, block positions, chapters, and parts never order the model.
7. **Every field states its type.** Each `field` and `subfield` needs `type`. Nothing is inferred from the name.
8. **There is no `translation` keyword.** A Translation is an `automation` that consumes an Event from an external bounded context.
9. **v0.8.0 adds method facts.** All are optional: scenario `case`, `empty_history`, dispatch assertions, aggregate `identity`, `lifecycle`, `evidence_source`, `evidence`, `decision`, hotspot kinds, `field_source`, and two key flags on fields. None of them adds a flow edge or a board position.
10. **An error step can name its refusal.** `error` is the reason for people. The optional `error_kind` is a stable name for software.

---

# Part I — The Event Modeling mental model

## 1. Memorize the shape: **5 - 4 - 6 - 4**

A compact scaffold for the cheat sheet is:

- **5 elements**
- **4 patterns**
- **6 workshop stages**
- **4 anti-patterns / smells**

The cheat sheet also contains **20 Event Modeling rules** and **10 facilitation rules**, but the 5-4-6-4 scaffold gives you the structure into which those rules fit.

### Retrieval prompt

Before reading further, answer from memory if you already know Event Modeling:

1. What are the five elements?
2. What are the four patterns?
3. What does an Event represent that a Command does not?
4. What question must every Read Model answer?

Do not worry about being wrong. The attempt itself is part of the learning loop.

---

## 2. The five elements

### 2.1 Event — a fact that already happened

An Event is a concrete fact in the domain. It is named in the past tense.

Examples:

- `Appointment Added`
- `Pet Added`
- `Payment Received`
- `Weather Forecast Changed`

In `.em.hcl`, Events are **canonical contracts owned by a bounded context**:

```hcl
bounded_context "appointments" {
  event "appointment_added" {}
}
```

The block label is the identity (`appointment_added`). A `title` is optional. When you omit it, the title is absent: tools show the label `appointment_added` as the identity. Add an explicit `title` only when you want human wording such as `Appointment Added`.

**Rule of thumb:** if the thing can still be rejected, it is probably not an Event yet.

---

### 2.2 Command — an intent to make something happen

A Command represents a request or intent. It can succeed or fail.

Examples:

- `Add Appointment`
- `Add Pet`
- `Cancel Subscription`

In HCL, Commands live **inside workflows** and point to the Event(s) they may produce:

```hcl
command "add_appointment" {
  to = [event.appointments.appointment_added]
}
```

A Command needs a reason to exist: an incoming flow from its issuer (a Screen or a Processor), or an explicit external trigger. `api_endpoint` on a Command records where code receives it, but it is not a reason.

---

### 2.3 Read Model — an answer to a concrete question

A Read Model makes facts usable. It is not just "some projection" or "some DTO". The Event Modeling discipline is stricter:

> **No question, no Read Model.**

The HCL language makes that discipline explicit by requiring `question`:

```hcl
readmodel "calendar" {
  question = "Which appointments are on the calendar?"
  from     = [event.appointments.appointment_added]
}
```

A good Read Model is easy to test because you can state exactly what question it answers.

---

### 2.4 Screen — where an actor observes or initiates behavior

A Screen is the interface of the modeled system at one step of a workflow: what one actor sees or sends at that step. A page that offers several actions is several Screens, one for each action. Its `kind` states the form: `"ui"` (the default) for a user interface, or `"api"` for a request to or a response from an API that a client program calls.

The cheat sheet emphasizes deliberately rough wireframes: keep the workshop focused on data and behavior, not visual design.

In HCL, a Screen can carry actor information, but a State View flow is declared canonically from the Read Model **to** the Screen:

```hcl
readmodel "calendar" {
  question = "Which appointments are on the calendar?"
  from     = [event.appointments.appointment_added]
  to       = [screen.calendar_ui]
}

screen "calendar_ui" {
  actor = actor.calendar_user
}
```

Actors are reusable catalog declarations. Their `title` is optional too:

```hcl
actor "calendar_user" {
  auth_required = true
}
```

---

### 2.5 Automation / gear — a machine reaction

On the visual cheat sheet, the gear means the computer reacts instead of a human.

There is an important HCL mapping to memorize:

> **Visual gear concept -> `processor` block.**  
> **Automation pattern -> `automation` workflow block.**

Example:

```hcl
automation "add_weather_forecast" {
  processor "weather_processor" {
    # from / to references omitted here
  }
}
```

This distinction prevents a common conceptual mistake: `automation` is not a nested element inside another workflow in v0.10.0. It is one of the three top-level workflow kinds (`state_change`, `state_view`, `automation`).

---

# Part II — The four patterns

## 3. Learn the patterns by contrasting them

Interleaving works well when categories are similar enough to be confused. So do not learn each Event Modeling pattern in isolation. Compare them side by side.

| Pattern | Core question | Typical flow | Human? | External boundary? | HCL workflow |
|---|---|---|---|---|---|
| State Change | What does someone want to change? | Screen/API -> Command -> Event | Often | No requirement | `state_change` |
| State View | What does someone need to know? | Event -> Read Model -> Screen/UI | Often | No requirement | `state_view` |
| Automation | What should the system do next by itself? | Internal Event -> Read Model/Processor -> Command -> Event | No | No external event input | `automation` |
| Translation | How do we translate another context/system's fact into our language? | External Event -> Read Model/Processor -> Command -> Internal Event | No | **Yes** | `automation` that consumes an external Event |

Four patterns map to three workflow keywords. A Translation is written as an `automation` whose input Event belongs to a bounded context with `external = true`. The typed IR marks each edge that starts at an external Event, so tools can show the Translation. The validator does not check whether an `automation` is "really" an Automation or a Translation; that is your modeling judgment.

### Retrieval cue

Cover the table and answer:

- Which pattern converts **intent into fact**?
- Which pattern converts **facts into an answer**?
- Which pattern is a **machine reaction to internal facts**?
- Which pattern is the same family of reaction but crosses an **external language/ownership boundary**?

---

## 4. State Change

### Mental model

A user or other trigger wants something to happen. The system evaluates the Command. If accepted, one or more Events record the resulting facts.

```text
Screen / API -> Command -> Event
```

### Minimal HCL shape

```hcl
actor "scheduler" {
  auth_required = true
}

bounded_context "appointments" {
  aggregate "appointment" {}

  event "appointment_added" {
    aggregate = aggregate.appointment
  }
}

board {
  workflows = [workflow.schedule_appointment]
}

state_change "schedule_appointment" {
  screen "schedule_appointment_ui" {
    actor = actor.scheduler
    to    = [command.add_appointment]
  }

  command "add_appointment" {
    aggregate = aggregate.appointments.appointment
    to        = [event.appointments.appointment_added]
  }
}
```

### What to notice

1. The Event is declared once inside the owning bounded context.
2. The workflow **references** the Event; it does not redeclare it.
3. `screen.schedule_appointment_ui -> command.add_appointment` is written once as `screen.to`.
4. `command.add_appointment -> event.appointments.appointment_added` is written once as `command.to`.
5. References are **unquoted traversals**, not strings.
6. Optional `title` attributes are omitted. The titles are absent, and tools show the labels.
7. The `board` block lists the workflow. It is the only source of story order.

### API screens

When a client program sends the Command through an API, the issuer is an API Screen. It names the actor that decides and carries the route. Do not put `api_endpoint` on the Command alone: that Command has no issuer and no actor, and it gets `EM404`.

```hcl
state_change "add_pet" {
  screen "add_pet_request" {
    kind         = "api"
    api_endpoint = "POST /owners/{ownerId}/pets"
    actor        = actor.clinic_staff
    to           = [command.add_pet]
  }

  command "add_pet" {
    to = [event.pet_management.pet_added]
  }
}
```

An API response is a Screen too: `readmodel.to = [screen.pets_response]` with `kind = "api"` and `api_endpoint = "GET /pets"`. A fact that another system reports, such as a payment webhook, is not an API Screen: model it as an Event of an `external = true` bounded context and translate it with an `automation`.

A Command must have a reason: a canonical incoming flow or `external_trigger = true`.

## 5. State View

### Mental model

Facts already exist. A Read Model folds or interprets those facts so a user/API can answer one question.

```text
Event -> Read Model -> Screen
```

### Minimal HCL shape

```hcl
state_view "view_calendar" {
  readmodel "calendar" {
    question = "Which appointments are on the calendar?"
    from     = [event.appointments.appointment_added]
    to       = [screen.calendar_ui]
  }

  screen "calendar_ui" {
    actor = actor.calendar_user
  }
}
```

The canonical direction matters:

- catalog Event -> Read Model is written as `readmodel.from = [event...]`;
- Read Model -> Screen is written as `readmodel.to = [screen...]`;
- reverse `screen.from = [readmodel...]` is invalid.

### The discipline that matters

Bad:

```hcl
readmodel "data" {
  question = "What data do we need?"
}
```

That question is too vague to constrain implementation or testing.

Better:

```hcl
question = "Which appointments do not yet have a weather forecast?"
```

The question is a design tool. It tells you what information belongs in the projection and what does not.

**Scenario cue:** a State View is specified as **GIVEN Event(s) -> THEN Read Model**. There is no `query` concept and no `when` step in a State View scenario.

## 6. Automation

### Mental model

The system reacts to **its own internal facts** and issues a new Command without a user screen.

A common shape is:

```text
Internal Event -> Read Model -> Processor -> Command -> Event
```

HCL example:

```hcl
automation "add_weather_forecast" {
  readmodel "appointments_without_weather_forecast" {
    question = "Which appointments still need a weather forecast?"
    from     = [event.appointments.appointment_added]
    to       = [processor.weather_processor]
  }

  processor "weather_processor" {
    to = [command.add_weather_forecast]
  }

  command "add_weather_forecast" {
    to = [event.weather.weather_predicted_for_appointment]
  }
}
```

Notice the canonical source-to-target spelling: `readmodel.to -> processor`, then `processor.to -> command`. Reverse forms such as `processor.from = [readmodel...]` and `command.from = [processor...]` are invalid.

When an `automation` consumes an Event from an external bounded context, the pattern is a Translation. You still write the `automation` keyword. Section 7 shows how.

## 7. Translation

### Mental model

Another context or external system speaks in its own language. Your system should not simply leak that language everywhere.

A Translation takes an external fact and turns it into a Command/Event in the receiving context's language.

```text
External Event -> Read Model / Processor -> Command -> Internal Event
```

First mark the source context as external:

```hcl
system "weather_provider" {
  external = true
}

bounded_context "weather_provider" {
  external = true
  owner    = system.weather_provider

  event "weather_forecast_changed" {}
}
```

Then translate it with an `automation`. The external input Event makes it a Translation:

```hcl
automation "translate_weather_change" {
  readmodel "changed_predictions" {
    question = "Which external weather predictions changed?"
    from     = [event.weather_provider.weather_forecast_changed]
    to       = [processor.translator]
  }

  processor "translator" {
    to = [command.translate_changed_weather]
  }

  command "translate_changed_weather" {
    to = [event.weather.updated_weather_prediction]
  }
}
```

The language has no `translation` keyword. The `external = true` flag on the bounded context is the only place that states the boundary. The typed IR marks the edge from `event.weather_provider.weather_forecast_changed` as external, and a tool that shows Translations derives them from that mark. The same canonical edge rule applies as in any Automation.

The validator does not compare the workflow with the `external` flag. If an `automation` that you call a Translation consumes only internal Events, the model is still valid. Whether that is the right model is your judgment.

A Translation can also feed an external Event directly into a Processor when no Read Model is needed:

```hcl
processor "translator" {
  from = [event.partner.payment_captured]
  to   = [command.confirm_order]
}
```

# Part III — From workshop to `.em.hcl`

## 8. The six workshop stages and their HCL destination

The cheat sheet's workshop is a progression from discovery to testable rules.

| Workshop stage | Goal | What you discover | Where it ends up in HCL |
|---|---|---|---|
| 1. Brainstorming | collect events | facts that happen | `event` blocks inside `bounded_context` |
| 2. The plot | find the story | business-time order | `board` workflow order; chapters when useful |
| 3. Storyboarding | common understanding | actor-visible screens | `actor`, `screen`, optionally `screen_image` |
| 4. Input / Output | information flow | Commands, Read Models, arrows | `command`, `readmodel`, `processor`, `from`, `to` |
| 5. Swimlanes | ownership | teams/systems/contexts that own data | `bounded_context`, `team`, `system`, `owner`, `external` |
| 6. Scenarios | business rules | pattern-specific scenarios: State Change uses Given/When/Then; State View uses Given/Then | `scenario`, `given`, `when`, `then`, `comment` |

Two anchor questions from the cheat sheet are particularly useful during discovery:

- **What is the first Event? What is the last Event?**
- **What happens next?**

When you reach scenarios, repeatedly ask whether there is a business rule you still have not covered.

---

## 9. Workshop mode and authoring mode are different

### Workshop mode

Optimize for shared understanding:

- start with Events;
- talk about facts and intent, not frameworks;
- avoid polishing diagrams;
- keep slices small;
- park uncertainty as a hotspot;
- avoid implementation arguments unless they affect business behavior.

### Authoring mode

Now become precise:

- identify bounded-context ownership;
- give contracts stable identities;
- add fields and reusable field types;
- add typed references;
- make every Read Model answer a concrete question;
- encode scenarios;
- validate the file.

Do not let the precision of HCL pull implementation detail *back into* the discovery workshop too early.

---

# Part IV — The `.em.hcl` language

## 10. The document model

A `.em.hcl` model contains five broad categories:

```text
catalog declarations
story (the board)
workshop notation
stream facts
workflows
```

### Catalog declarations

- `bounded_context`
- `actor`
- `team`
- `system`

Inside a bounded context:

- `aggregate`
- `field_type`
- `event`

### Story

- `board` (exactly one per model; it has no label)

### Workshop notation

- `chapter`
- `part`
- `hotspot`
- `evidence_source` and `evidence`
- `decision`

### Stream facts

- `lifecycle` (see section 14)

### Workflows

- `state_change`
- `state_view`
- `automation`

Translation is not a separate keyword. It is an `automation` that consumes an external Event.

A current v0.10.0 model is **one `.em.hcl` file or one folder of `.em.hcl` files**. A folder model is one model that you write in several files. Section 11 tells how the files join. The model has exactly one `board` block.

### Source syntax vs typed model

`.em.hcl` is the human/LLM authoring syntax. After validation, downstream tooling should consume the normalized typed model / IR rather than reason directly from raw HCL. The typed model exposes literal titles (absent when omitted), the board sequence, the off-board workflows, and a canonical source-to-target `Edges` list. An edge that starts at a catalog Event carries the `external` value of that Event's context.

The IR also distinguishes semantic information from presentation information. For example, `aggregate`, `from`, `to`, `question`, and `actor` affect the modeled behavior/contracts, while `group_id`, `tags`, `sketched`, `prototype`, and `list_element` are presentation/workshop metadata.

---

## 11. Identities, titles, and story order

### Block labels are identities

```hcl
state_change "add_pet" {}
```

- identity: `add_pet`
- title: absent (a tool shows the identity `add_pet`)

Labels use `lower_snake_case`. Do not repeat identity using `id`, `name`, `type`, `slice_type`, or an index attribute.

### Titles are never derived

For labeled declarations, `title` is optional. When you omit it, the title is absent. The typed model does not make a title from the label, and the formatter never writes one. A tool shows the identity separately. It may show the identity when the title is absent, but it does not present the identity as title text.

Write a title when you want human wording:

```hcl
event "payment_failed" {
  title = "Card Payment Was Declined"
}
```

Required semantic data stays required: for example `readmodel.question`, `actor.auth_required`, field and subfield `type`, hotspot `question`, board and chapter `workflows`, and part `chapters`.

### The board is the story order

Do not add bookkeeping such as:

```hcl
index    = 4
spec_row = 12
```

The `board` block carries the story order:

```hcl
board {
  workflows = [workflow.register_pet, workflow.pet_directory]
}
```

A model has exactly one `board` block (`EM015`). Each entry names an existing workflow, and an entry may appear only once (`EM016`). The board is the only source of story order. Top-level block position, file names, chapters, and parts never order the model.

The list may omit workflows. A workflow that the board omits is **off-board**: it is part of the model and passes every rule, but it is not in the story sequence. No profile reports it. So you can add a workflow first and put it on the board later.

Order still matters inside blocks: scenario steps, field declarations, and explicit reference lists keep their source order. The formatter preserves block and scenario-step order.

### Folder models

A folder model is a folder of `.em.hcl` files that form one model. Every `.em.hcl` file directly in the folder joins the model. Subfolders, other files, and files with a name that starts with a dot do not join. File names have no meaning for the model. You can move whole blocks between files, or rename files, and the typed model and the diagnostic codes stay the same. Only source locations change.

A block never spans files. Each bounded context, with its events, aggregates, and field types, stays in one file. A reference can point to a block in any file of the folder. Each ID space works as in one file, so the same workflow ID in two files is `EM002`. The one `board` block and any `chapter` blocks may be in any file.

```text
clinic/
  board.em.hcl
  catalog.em.hcl
  register-pet.em.hcl
  pet-directory.em.hcl
```

A folder with only one `.em.hcl` file works exactly like that file. Section 25 tells how chapters group workflows and how parts group chapters.

## 12. Typed references: the most important HCL syntax habit

The language deliberately distinguishes literal data from relationships.

### Quoted values are data

```hcl
description = "Registers a new pet."
title       = "Register a Pet" # optional human wording
```

### Unquoted traversals are references

```hcl
to    = [event.pet_management.pet_added]
actor = actor.clinic_staff
```

### Do not do this

```hcl
to = ["event.pet_management.pet_added"]
```

That is a string, not a typed reference.

### Useful reference forms

| Target | Form |
|---|---|
| bounded context | `bounded_context.clinic` |
| actor | `actor.clinic_staff` |
| team | `team.clinic_team` |
| system | `system.partner` |
| workflow | `workflow.add_pet` |
| Event | `event.pet_management.pet_added` |
| aggregate | `aggregate.pet_management.pet` |
| local aggregate while inside owning context | `aggregate.pet` |
| field type | `field_type.pet_management.pet_id` |
| local field type while inside owning context | `field_type.pet_id` |
| local workflow element | `command.add_pet` |
| workflow-qualified element for a record | `command.add_pet.add_pet_command` |
| field of an element | `command.add_pet.field.pet_name` |
| lifecycle state for a record | `state.pet.registered` |

The workflow-qualified form is useful when a top-level record (`hotspot`, `evidence`, or `decision`) needs to point into a particular workflow. Section 17 explains field references.

---

## 13. Bounded contexts own domain contracts

Events, aggregates, and field types belong to a bounded context.

```hcl
bounded_context "pet_management" {
  aggregate "pet" {}

  field_type "pet_id" {
    type         = "Int"
    id_attribute = true
    example      = 5
  }

  event "pet_added" {
    aggregate = aggregate.pet

    field "pet_id" {
      type = field_type.pet_id
    }
  }
}
```

Notice the local references inside the owning context:

```hcl
aggregate = aggregate.pet
 type      = field_type.pet_id
```

Outside that context, use the qualified form:

```hcl
aggregate.pet_management.pet
field_type.pet_management.pet_id
event.pet_management.pet_added
```

---

## 14. Aggregates

An aggregate is a context-owned consistency boundary.

```hcl
aggregate "pet" {
  title       = "Pet"
  description = "Consistency boundary for pet details."
}
```

`title` and `description` are optional for aggregates in v0.10.0.

Commands and Events may reference aggregates, and they may declare aggregate dependencies when behavior spans another consistency boundary:

```hcl
aggregate_dependencies = [aggregate.owner_management.owner]
```

Do not treat aggregates as a substitute for Event Modeling. The behavior timeline still comes first.

### Stream identity

A stream is the history of the events of one aggregate instance. `identity` names the field type that tells one stream from another:

```hcl
aggregate "booking" {
  identity = field_type.booking_id
}
```

Then every Event with `aggregate = aggregate.booking` must carry a top-level field of that field type. A `fields` list entry `field_type.booking_id` counts. A field named `booking_id` with the type `"UUID"` does not count. A missing identity field is `EM018`.

### Lifecycle

A `lifecycle` is a top-level block. It lists the states of a stream and the moves between them:

```hcl
lifecycle "booking" {
  aggregate = aggregate.booking.booking

  state "open" {
    path = "main"
  }

  state "canceled" {
    end  = true
    path = "cancel"
  }

  transition "cancel_booking" {
    command = command.cancel_booking.cancel_booking
    events  = [event.booking.booking_canceled]
    before  = [state.open]
    after   = state.canceled
  }

  invalid_transition "cancel_canceled_booking" {
    command = command.cancel_booking.cancel_booking
    reason  = "A canceled booking cannot be canceled again."
    before  = [state.canceled]
  }
}
```

Notice:

1. `aggregate`, `command`, and `events` use qualified forms.
2. `state.<id>` works only inside its lifecycle. A record outside it writes `state.booking.open`.
3. `before = []` states that the transition starts the stream.
4. An `invalid_transition` is the source of a `state_violation` scenario.
5. A lifecycle adds no flow edge. The validator does not compare it with the edges or with the scenarios.

A broken lifecycle is `EM017`: a second lifecycle for one aggregate, no `state`, an empty `events` or invalid `before` list, one state and command pair that is both valid and invalid, or a transition Event of another aggregate.

On a Command, `creates_aggregate = true` states that at least one successful outcome creates a stream. It does not require a lifecycle.

---

## 15. Reusable field types

Use a `field_type` when the same ubiquitous-language concept appears in multiple contracts.

```hcl
field_type "owner_id" {
  type         = "Int"
  example      = 42
  id_attribute = true
}
```

Then reuse it. Every `field` names its type explicitly, even when the field name matches the `field_type` name:

```hcl
field "owner_id" {
  type = field_type.owner_management.owner_id
}
```

The language never infers a type from the field name. A `field` or `subfield` without `type` is error `EM009`. The same rule holds everywhere: in events, workflow elements, tables, scenario steps, and nested subfields. The field name and the type name may differ:

```hcl
field "created_by" {
  type = field_type.owner_management.owner_id
}
```

To attach several typed fields at once, list their field types:

```hcl
fields = [field_type.owner_management.owner_id, field_type.owner_management.owner_name]
```

Each entry becomes one field named after the last segment of the reference. Use
a `field` block instead when a field needs `id_attribute`, `example`,
`optional`, or `pii`. List entries come first, then any `field` blocks.

For one-off technical or transport data, a built-in type can be inline:

```hcl
field "request_id" {
  type = "UUID"
}
```

A `field_type` declaration always states an explicit built-in type.

Supported built-in types in v0.10.0:

`String`, `Boolean`, `Double`, `Decimal`, `Long`, `Custom`, `Date`, `DateTime`, `UUID`, `Int`.

Fields are required by default. Use:

```hcl
optional = true
```

only when absence is genuinely valid.

Use:

```hcl
pii = true
```

for personally identifiable information.

### Correlation and deduplication keys

Two optional flags mark the fields that link and deduplicate outside facts:

```hcl
field "payment_reference" {
  type              = "String"
  deduplication_key = true
}
```

`correlation_key = true` states that the value links an outside fact to an entity of your system. `deduplication_key = true` states that a second delivery with the same value records no new fact. Write them on `field` and `subfield` blocks, not on a `field_type`. They add no diagnostic.

---

## 16. Lists and structured data

A custom reusable field type can contain nested subfields:

```hcl
field_type "owner_pets" {
  type        = "Custom"
  cardinality = "List"

  example = [{
    id        = 5
    name      = "Mochi"
    birthDate = "2020-01-12"
    type      = "Cat"
  }]

  subfield "id" {
    type         = "Int"
    id_attribute = true
  }

  subfield "name" {
    type = "String"
  }
}
```

Examples are native HCL literals, and the validator checks that examples match the declared type.

---

## 17. One edge, one canonical declaration

The current schema does **not** allow you to choose either endpoint. Each semantic edge has one canonical spelling. This reduces ambiguity for humans, diffs, formatters, and LLM generation.

### Rule 1 — workflow-local source: write `to` on the source

```hcl
screen "add_pet_form" {
  to = [command.add_pet]
}

command "add_pet" {
  to = [event.pet_management.pet_added]
}
```

Do **not** reverse the first edge onto the Command:

```hcl
# Invalid
command "add_pet" {
  from = [screen.add_pet_form]
}
```

### Rule 2 — catalog Event source: write `from` on the receiver

Catalog Events do not contain workflow-specific edges, so the receiving element records the incoming relationship:

```hcl
readmodel "pets" {
  question = "Which pets are registered?"
  from     = [event.pet_management.pet_added]
  to       = [screen.pets]
}

screen "pets" {}
```

The canonical patterns are:

- State Change: `screen.to -> command`; `command.to -> event`
- State View: `event -> readmodel.from`; `readmodel.to -> screen`
- Automation (including Translation): `event -> readmodel.from` or `processor.from`; `readmodel.to -> processor`; `processor.to -> command`; `command.to -> event`

Reverse forms such as `screen.from = [readmodel...]`, `processor.from = [readmodel...]`, and `command.from = [processor...]` are invalid.

### Retrieval rule

When unsure where an edge goes, ask:

> **Who is the source?**

If the source is a workflow element, put `to` on it. If the source is a catalog Event, put `from` on the receiving workflow element.

### Field references and field sources

A field reference names one field of an element. Write the element reference, then `.field.`, then the field name. Add `.field.<name>` again for each subfield:

```text
event.booking.booking_opened.field.guest_name
command.open_booking.field.address.field.city
```

A field reference names a field definition, not a value. It has no index such as `[0]`.

A `field_source` block in a workflow states where the value of one field comes from:

```hcl
field_source {
  inputs = [screen.booking_form.field.name]
  target = command.open_booking.field.guest_name
}
```

The rule follows the edges. Each input element must reach the target element along one canonical edge of the same workflow. An Event or Command field takes exactly one input. A Read Model, Screen, or Processor field can take several. Write the conversion or derivation rule in `description`. The language does not execute it. A broken field source is `EM202`.

# Part V — Scenarios: make the slice testable

## 18. Scenario grammar is pattern-specific

A `scenario` lives beside the workflow it specifies. Its `title` is optional; when omitted, the title is absent. Source order is scenario order.

The important change is that **not every pattern has a `when` step**:

| Workflow | Given | When | Then | Cardinality |
|---|---|---|---|---|
| State Change | Event | Command | Event or Error | zero or more `given`, exactly one `when`, one or more `then` |
| State View | Event | **none** | Read Model or Error | one or more `given` (or none with `empty_history = true`), **zero `when`**, one or more `then` |
| Automation, action form (including Translation) | Event or Read Model | Processor or Command | Event or Error, and Command when `when` is a Processor | exactly one `when`, one or more `then` |
| Automation, view form | Event | **none** | Read Model of the same automation, or Error | one or more `given` (or none with `empty_history = true`), **zero `when`**, one or more `then` |

Each step has exactly one typed target. `error` is a literal string.

There is **no `query` target or Query concept** in the language.

### Scenario cases

`case` states the kind of business rule that one scenario covers. It helps a reader and a coverage tool count the cases of each Command and each Read Model:

```hcl
scenario "canceled_booking_is_not_confirmed" {
  case = "state_violation"

  given { event = event.booking.booking_opened }
  given { event = event.booking.booking_canceled }
  when  { command = command.confirm_booking }
  then  { error = "A canceled booking cannot be confirmed." }
}
```

Command scenarios (`state_change` and the automation action form) use `happy_path`, `variant`, `refused_input`, `state_violation`, `business_duplicate`, `limit`, `authorization`, `alternative_path`, `external_failure`, or `compensation`. View scenarios (`state_view` and the automation view form) use `appear`, `change`, or `disappear`. A case from the wrong group is `EM304`. The validator does not compare the case with the steps.

## 19. State Change scenario

Mental shape:

```text
Given Event(s)
When  Command
Then  Event or Error
```

Example:

```hcl
scenario "add_pet_success" {
  given {
    event = event.owner_management.owner_registered
  }

  when {
    command = command.add_pet
  }

  then {
    event = event.pet_management.pet_added
  }
}
```

Error path:

```hcl
scenario "add_pet_validation_error" {
  when {
    command = command.add_pet
  }

  then {
    error = "Pet name is required"
  }

  comment {
    description = "A pet must have a name before it can be registered."
  }
}
```

A semantic scenario note belongs in a `comment` block. Normal HCL comments are not semantic model content.

### Error kinds

`error` is text for a person, and its wording can change. If software reacts to the refusal, add an `error_kind`. API clients, tests, and generated code can use this name:

```hcl
then {
  error      = "The withdrawal exceeds the balance."
  error_kind = "insufficient_funds"
}
```

You select the names. Write them in lower snake case (`EM003`). Use the same name in each scenario of the workflow that shows the same refusal. The validator does not compare the names, so check the spelling. `error_kind` on a step that targets something else is `EM304`.

Do not confuse it with `case`. `case` states which kind of rule the scenario covers, from a closed list. `error_kind` states which refusal occurs.

## 20. State View scenario

Mental shape:

```text
Given Event(s)
Then  Read Model or Error
```

This mirrors the Event Modeling examples directly: **Given Student Registered, then Students to Welcome**. There is no artificial Query or `when` step.

```hcl
scenario "registered_student_needs_welcome" {
  given {
    event = event.students.student_registered
  }

  then {
    readmodel = readmodel.students_to_welcome
  }
}
```

A State View scenario must have at least one Event `given`, **no `when` blocks**, and one or more `then` steps, unless it states an empty start (see below). A `query = ...` attribute is unknown syntax and is rejected.

### Empty starting history

To state what a view shows before any event, write `empty_history = true` and no `given` step:

```hcl
scenario "no_booking_yet" {
  empty_history = true

  then {
    expect_empty_list = true
    readmodel         = readmodel.open_bookings
  }
}
```

A `given` step together with `empty_history = true` is `EM301`. `empty_history` works on `state_view` scenarios and automation view form scenarios. On other scenarios it is `EM304`.

## 21. Automation scenarios (including Translation)

An `automation` scenario has one of two forms. The count of `when` steps selects the form.

An action form scenario specifies what the automation does. It is the same for an Automation and a Translation:

- `given` targets an Event or Read Model;
- there is exactly one `when`;
- `when` targets a Processor or Command;
- `then` targets an Event or Error. If `when` targets a Processor, `then` can also target a Command of the same automation.

This lets the scenario specify machine-driven behavior without inventing a fake human Screen.

```hcl
scenario "confirmation_is_requested" {
  given { readmodel = readmodel.orders_needing_confirmation }
  when  { processor = processor.confirmation_processor }
  then  { event = event.notifications.order_confirmation_requested }
}
```

A view form scenario (since v0.6.0) specifies the to-do list of the automation. It has the shape of a State View scenario:

- `given` targets an Event. There is at least one, unless `empty_history = true`.
- there is no `when`;
- `then` targets a Read Model of the same automation, or an Error.

Use it to show when a row enters the to-do list and when the completion event removes it:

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

A view form scenario does not run the processor. A `then` Event in a scenario without `when` is `EM303`.

### Dispatch and no-dispatch assertions

In an action form scenario whose `when` targets a Processor, a `then` Command step states that the Processor issues that Command:

```hcl
scenario "payment_becomes_deposit" {
  given { event = event.payments.payment_received }
  when  { processor = processor.deposit_translator }
  then  { command = command.record_deposit }
}
```

`expect_no_dispatch = true` states the opposite: the Processor does not issue the Command in this situation:

```hcl
then {
  expect_no_dispatch = true
  command            = command.record_deposit
}
```

Notice:

1. Use the local form `command.<id>`. A Command of another workflow is `EM101`.
2. A `then` Command after a `when` Command, or in a `state_change` or `state_view` scenario, is `EM303`.
3. `expect_no_dispatch` on another step, or with fields on the same step, is `EM304`.
4. One scenario that both issues and does not issue the same Command is `EM305`.
5. The validator does not require a `processor.to` edge to the Command.

# Part VI — Workshop notation in HCL

## 22. Actors

```hcl
actor "clinic_staff" {
  title         = "Clinic staff"
  auth_required = true
}
```

Screens can reference actors to preserve the actor-lane information from the workshop.

---

## 23. Teams and systems

```hcl
team "clinic_team" {
  title = "Clinic Team"
}

system "weather_provider" {
  title    = "Weather Provider"
  external = true
}
```

These declarations can own bounded contexts and encode the ownership knowledge discovered in swimlanes.

---

## 24. Hotspots, evidence, and decisions

Do not guess when the domain is unclear.

```hcl
hotspot "weather_source" {
  question = "Which provider is authoritative for changed forecasts?"
  status   = "open"
  on       = workflow.translate_weather_change
}
```

A hotspot is durable model information: an unresolved question, blocker, or dispute that should remain visible until resolved.

The visual workshop uses red notes; HCL uses a `hotspot` block.

`status` can be `"open"` or `"resolved"`. If you omit it, the hotspot is open.
Marking it resolved stops `EM406`; it does not delete the question or its attachment.
Keep the question when it explains a decision that future readers need.

### Kinds of hotspots

A hotspot can state its kind, its category, the answers on offer, and the part of the model that a request concerns:

```hcl
hotspot "refund_rule" {
  kind     = "assumption"
  category = "rule"
  question = "Does the guest lose the deposit after a cancellation?"
  options  = ["The guest loses the deposit.", "The guest gets the deposit back."]
  on       = command.cancel_booking.cancel_booking
}
```

`kind` is `"question"` (the default), `"assumption"`, or `"request"`. A request needs `concerns`, for example `concerns = "scenario"`. Other kinds must not have `concerns`. `category` is one of `"action"`, `"data"`, `"next"`, `"rule"`, `"example"`, `"view"`, `"who"`, and `"time"`. Each `options` string must not be empty. Only `status` controls `EM406`.

### Evidence

An `evidence_source` names a place that facts come from. An `evidence` record states that the source supports one model part, and how certain that is:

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

`certainty` is `"stated"`, `"implied"`, or `"assumed"`. A `"stated"` or `"implied"` record needs a `source`. An `"assumed"` record can omit it. Evidence never changes a diagnostic.

### Decisions

A `decision` records one choice that shapes the model, and its reason:

```hcl
decision "one_open_bookings_list" {
  kind      = "accepted_debt"
  signal    = "EM403"
  statement = "The open bookings list reads two events."
  reason    = "The guest sees one list. A split gives two lists with one purpose."
  on        = readmodel.open_bookings.open_bookings
}
```

`kind` is `"choice"` (the default) or `"accepted_debt"`. Only accepted debt can name a `signal`. The decision does not remove the signal or change its severity. Omit `on` for a decision about the whole model. A decision cannot attach to a hotspot.

### What a record can point at

`hotspot`, `evidence`, and `decision` use the same `on` targets: catalog items, workflows, owners, actors, workflow-qualified elements, lifecycle parts such as `transition.booking.cancel_booking`, and field references. A hotspot and evidence can also name a decision. Evidence can also name a hotspot. Another kind is `EM101`.

[RFC 0003](../rfcs/0003-hotspot-resolution.md) proposes an optional `resolution`
reference from a hotspot to a decision that owns the answer.
It is a proposal, not v0.10.0 syntax. The current CLI does not accept it.

---

## 25. Chapters and parts

A chapter names a group of workflows. Its `workflows` list is a **set**: the order of the entries has no meaning.

```hcl
chapter "pet_registration" {
  title = "Pet Registration"
  workflows = [
    workflow.show_owner_details,
    workflow.add_pet,
    workflow.list_pet_types,
  ]
}
```

The rules:

- The `workflows` list must not be empty (`EM005`).
- Each entry names an existing workflow. A repeated entry in one chapter is `EM002`.
- A workflow belongs to at most one chapter (`EM014`). A workflow may belong to no chapter, and that has no diagnostic.
- Chapters may live in any file of a folder model.
- A chapter may contain off-board workflows.

Chapters never change the board, and the board never changes chapters. A grouped view may filter the board sequence by chapter, but the story order always comes from the `board` block. The workflows of one chapter do not need to be next to each other on the board.

### Parts

A model with many chapters can group them. A `part` names a group of chapters, as the parts of a book do. Its `chapters` list is also a **set**.

```hcl
part "clinic_records" {
  title    = "Clinic Records"
  chapters = [chapter.pet_registration]
}
```

The rules are the rules of a chapter, one level up:

- The `chapters` list must not be empty (`EM005`).
- Each entry names an existing chapter. A repeated entry in one part is `EM002`.
- A chapter belongs to at most one part (`EM019`). A chapter may belong to no part, and that has no diagnostic.
- Parts do not nest, and they may live in any file of a folder model.

Parts never change the board or the chapters. A view that shows parts in story order takes that order from the board. Do not add parts to a small model: use them when one list of chapters is too long to read.

---

## 26. Workflow status

Allowed workflow status values:

- `created`
- `planned`
- `assigned`
- `in_progress`
- `review`
- `blocked`
- `done`
- `informational`

Example:

```hcl
state_change "add_pet" {
  title  = "Add Pet"
  status = "planned"
}
```

The cheat sheet uses status to communicate implementation state while keeping the slice itself as the unit of behavior.

---

# Part VII — The anti-patterns: train your eyes

## 27. Left chair

Shape:

```text
1 Command -> many Events
```

Possible meaning: the Command is doing too much or mixing several business capabilities.

This is **not automatically invalid**. It is a smell to investigate.

Ask:

> If I split this Command by user intent, do the Events naturally separate?

---

## 28. Right chair

Shape:

```text
many Events -> 1 Read Model
```

Possible meaning: the Read Model is answering several questions at once.

Ask:

> Can I state the Read Model's question in one precise sentence?

If not, split the view by question.

---

## 29. Bed

Shape:

```text
1 Screen -> many Commands
```

Possible meaning: the screen is bundling unrelated intents.

Ask:

> Is this one user goal or several independent actions merely placed on the same UI?

UI layout alone should not define your behavioral slices.

---

## 30. Shelf

Shape:

```text
1 workflow -> many scenarios
other workflows -> none
```

The signal `EM405` needs two or more workflows and two or more scenarios in the model.

Possible meaning: the team wrote scenarios for one convenient slice and stopped specifying the rest of the model.

Ask:

> Which important slices still rely on implicit business rules?

---

# Part VIII — What the validator can and cannot do

## 31. Hard errors, diagnostics, and validation profiles

The validator rejects problems such as:

- invalid HCL or unknown syntax;
- invalid labels or nesting;
- missing required semantic attributes;
- wrong literal types and invalid examples;
- duplicate identities;
- unresolved or wrong-kind references;
- non-canonical / invalid flow directions;
- invalid pattern-specific scenario structure or targets;
- a missing or repeated `board` block, or a repeated board entry;
- a field or subfield without `type`;
- a workflow in more than one chapter;
- a chapter in more than one part.

Run the default `valid` profile:

```text
emhcl validate my-model.em.hcl
```

Or choose explicitly:

```text
emhcl validate --profile workshop my-model.em.hcl
emhcl validate --profile valid my-model.em.hcl
emhcl validate --profile strict my-model.em.hcl
```

Diagnostics use stable `EMxxx` codes: `EM0xx` structural, `EM1xx` references, `EM2xx` flow, `EM3xx` scenarios, and `EM4xx` modeling judgment. Treat diagnostics as part of the authoring loop, not a final ceremony.

Core diagnostics (`EM000` to `EM303`) are errors in every profile, and any of them prevents the typed IR. The profile only sets the severity of the judgment signals. `validate` fails when a judgment signal has error severity, but a tool that renders or exports still receives the typed IR and reports the rejection separately.

After validation, canonicalize the source:

```text
emhcl fmt -w my-model.em.hcl
```

Formatting normalizes whitespace and attribute order but preserves semantically meaningful block and scenario order.

## 32. Warnings, profiles, and human judgment

Some Event Modeling quality checks need judgment rather than hard rejection:

- Command with no incoming flow or explicit external trigger (`EM404`);
- left chair;
- right chair;
- bed;
- shelf;
- open hotspot (`EM406`).

Profile behavior:

- `workshop`: judgment diagnostics are informational, so incomplete discovery remains easy to work with;
- `valid` (default): judgment diagnostics are warnings;
- `strict`: an unreasoned Command (`EM404`) and open hotspot (`EM406`) become errors; the four visual smells remain non-blocking judgment signals.

A valid file can still be a poor model.

> **Syntax and reference correctness are machine-checkable. Business clarity is not fully machine-checkable.**

Use strictness to make an agent-ready model more explicit; do not use permissiveness to hide uncertainty. Unknown business facts belong in `hotspot` blocks. The `strict` profile rejects policy; it does not hide diagrams or other tool output.

# Part IX — The 20 Event Modeling rules, organized for memory

Instead of memorizing a flat list, chunk them into five groups.

## 33. Facts and time

1. Start with Events.
2. Model facts rather than speculative ideas.
3. Read business time from left to right.
4. If order is unclear, capture a hotspot.
5. Name things by intent.

### HCL consequence

Declare canonical past-tense Events, list workflows on the `board` in business-time order, and use `hotspot` rather than inventing certainty.

---

## 34. Use the four patterns deliberately

6. Keep to the four Event Modeling patterns.
7. Distinguish State Change, State View, Automation, and Translation.
8. Every Command needs a reason.
9. Do not add Commands merely to fill a diagram.
10. Every Read Model answers a question.
11. Without a question, do not create a Read Model.

### HCL consequence

The language gives you three workflow block kinds (`state_change`, `state_view`, `automation`; a Translation is an `automation` with an external input Event), typed flow directions, API Screens (`kind = "api"`), `external_trigger`, and mandatory `readmodel.question`.

---

## 35. Treat uncertainty as information

12. Do not guess.
13. Unknowns become hotspots.

### HCL consequence

Use a `hotspot` block and resolve it later without weakening contracts everywhere else.

---

## 36. Keep slices small

14. Keep slices small.
15. Aim for one business capability per slice.
16. Prefer simplicity.
17. Suspicious complexity often signals a modeling problem.

### HCL consequence

Each workflow should be independently valuable and independently testable. Use anti-pattern warnings as prompts to split overloaded slices.

---

## 37. Optimize for shared understanding

18. Optimize for conversation.
19. Shared understanding matters more than pretty diagrams.
20. Model behavior rather than static structure.

### HCL consequence

Do not turn `.em.hcl` into an object-model dump. The file should still read as a story of behavior and information flow.

---

# Part X — A practical authoring algorithm

## 38. Start from a blank `.em.hcl` file

Use this sequence.

### Step 1 — Write only the Events in plain language

Example:

```text
Appointment Added
Weather Predicted for Appointment
Weather Forecast Changed
Updated Weather Prediction
```

Do not think about classes, tables, endpoints, Kafka topics, or controllers yet.

### Step 2 — Put them in business-time order

Ask:

- What is first?
- What is last?
- What happens next?

Record uncertainty as hotspots. This order becomes the `board` list.

### Step 3 — Assign ownership

Which bounded context owns each fact?

Example:

```text
Appointments       -> Appointment Added
Weather            -> Weather Predicted for Appointment
Weather Provider   -> Weather Forecast Changed   [external]
Weather            -> Updated Weather Prediction
```

### Step 4 — Declare contexts, Events, and reusable field types

Now begin HCL.

### Step 5 — Identify slices

For each transition, choose **one of four** patterns.

Do not invent a fifth causal shape.

### Step 6 — Add screens, Commands, Read Models, and processors

Add only the elements required by the pattern.

### Step 7 — Add canonical flows

Use typed traversals and write each edge exactly once in its canonical direction:

- workflow-local source -> `to` on the source;
- catalog Event source -> `from` on the receiver.

### Step 8 — Add fields

Prefer reusable `field_type` for domain concepts that recur.

### Step 9 — Add scenarios

Happy path first, then business-rule failures.

### Step 10 — Format and validate

```text
emhcl fmt -w my-model.em.hcl
emhcl validate my-model.em.hcl
```

Before handing the model to a software-generating agent, also run:

```text
emhcl validate --profile strict my-model.em.hcl
```

### Step 11 — Review smells

Search for:

- left chair;
- right chair;
- bed;
- shelf;
- vague Event names;
- vague Read Model questions;
- Commands with no reason;
- external facts that are modeled in a bounded context without `external = true`.

---

# Part XI — Worked example -> faded example -> independent example

## 39. Worked example: Pet registration

Read the whole slice once. Then close it and redraw the flow from memory. Notice how the current schema omits optional titles while keeping semantic constraints explicit.

```hcl
actor "clinic_staff" {
  auth_required = true
}

bounded_context "owner_management" {
  event "owner_registered" {}
}

bounded_context "pet_management" {
  aggregate "pet" {}

  field_type "pet_name" {
    type    = "String"
    example = "Mochi"
    pii     = true
  }

  event "pet_added" {
    aggregate = aggregate.pet

    field "pet_name" {
      type = field_type.pet_name
    }
  }
}

board {
  workflows = [workflow.add_pet]
}

state_change "add_pet" {
  screen "add_pet_form" {
    actor = actor.clinic_staff
    to    = [command.add_pet]
  }

  command "add_pet" {
    to = [event.pet_management.pet_added]

    field "pet_name" {
      type = field_type.pet_management.pet_name
    }
  }

  scenario "add_pet_success" {
    given {
      event = event.owner_management.owner_registered
    }

    when {
      command = command.add_pet
    }

    then {
      event = event.pet_management.pet_added
    }
  }

  scenario "add_pet_validation_error" {
    when {
      command = command.add_pet
    }

    then {
      error = "Pet name is required"
    }
  }
}
```

### Self-explanation prompts

Answer without looking back:

1. Why is `pet_added` not declared inside `state_change "add_pet"`?
2. Why is `pet_name` a `field_type` rather than just a string literal everywhere?
3. Why is `event.pet_management.pet_added` qualified but `command.add_pet` local?
4. What makes `add_pet_validation_error` a State Change scenario?
5. Which element gives the Command a reason to exist?
6. Which titles are omitted, and what does a tool show in their place?
7. What does the `board` block decide, and what does it not decide?

---

## 40. Faded example: complete a State View

Fill every `???` before opening the answer. Pay special attention to **canonical flow direction** and the absence of `when`.

```hcl
state_view "show_pet_details" {
  readmodel "pet_details" {
    question = ???
    from     = [???]
    to       = [???]
  }

  screen "pet_details_screen" {
    actor = ???
  }

  scenario "pet_details_loaded" {
    given {
      event = ???
    }

    then {
      readmodel = ???
    }
  }
}
```

<details>
<summary>Answer</summary>

```hcl
state_view "show_pet_details" {
  readmodel "pet_details" {
    question = "What are the current details of this pet?"
    from     = [event.pet_management.pet_added]
    to       = [screen.pet_details_screen]
  }

  screen "pet_details_screen" {
    actor = actor.clinic_staff
  }

  scenario "pet_details_loaded" {
    given {
      event = event.pet_management.pet_added
    }

    then {
      readmodel = readmodel.pet_details
    }
  }
}
```

</details>

## 41. Independent example: choose the pattern first

Problem:

> An external payment provider emits `PaymentCaptured`. Your Orders context should react by issuing `ConfirmOrder`, producing `OrderConfirmed`.

Before writing HCL, answer:

1. State Change, State View, Automation, or Translation?
2. Which bounded context must be marked external?
3. What is the incoming Event?
4. What Command is issued in your language?
5. What Event is produced in your language?

<details>
<summary>Pattern answer</summary>

This is a **Translation**, because the initiating Event belongs to an external bounded context/system. In HCL you write it as an `automation`, and you mark the payment provider's bounded context with `external = true`.

A likely causal shape is:

```text
PaymentCaptured [external]
    -> payment read model / translator processor
    -> ConfirmOrder
    -> OrderConfirmed [internal]
```

</details>

Write the HCL yourself before comparing it to any example.

---

# Part XII — Error-spotting drills

## 42. Interleaved validity quiz

For each item decide:

- **invalid** — validator-level problem;
- **valid but suspicious** — Event Modeling warning/smell;
- **valid**.

### A

```hcl
event "order_placed" {
  title = "Order Placed"
}
```

<details><summary>Answer</summary>
Invalid. Events are bounded-context-owned contracts and must be inside a `bounded_context`.
</details>

### B

```hcl
to = ["event.orders.order_placed"]
```

<details><summary>Answer</summary>
Invalid. Relationships are typed, unquoted HCL traversals.
</details>

### C

```hcl
readmodel "order_summary" {
  title = "Order Summary"
}
```

<details><summary>Answer</summary>
Invalid. A Read Model requires a concrete `question`.
</details>

### D

```text
One command -> five semantically unrelated events
```

<details><summary>Answer</summary>
Potentially valid HCL, but a **left chair** smell. Investigate whether several capabilities are hidden inside one Command.
</details>

### E

```text
One screen -> four unrelated commands
```

<details><summary>Answer</summary>
Potentially valid HCL, but a **bed** smell.
</details>

### F

An `automation` that the author calls a Translation consumes only `event.orders.order_placed`, where `orders` is internal.

<details><summary>Answer</summary>
Valid. Since v0.5.0 the language has no `translation` keyword and no rule that compares a workflow with the `external` flag. The typed IR shows no external edge, so tools present it as a plain Automation. Whether that is right is a modeling judgment: if the fact really comes from another system, move the Event to a bounded context with `external = true`; if the fact is internal, stop calling the slice a Translation.
</details>

### G

A **State Change** scenario contains two `when` blocks.

<details><summary>Answer</summary>
Invalid. State Change scenarios require exactly one `when`, and it targets a Command.
</details>

### H

A State View scenario contains:

```hcl
when {
  query = readmodel.order_summary
}
```

<details><summary>Answer</summary>
Invalid twice over. State View scenarios have **zero `when` blocks**, and `query` is not part of the language. Use one or more Event `given` steps followed by one or more `then { readmodel = ... }` steps.
</details>

---

# Part XIII — Facilitation rules you should actually use

## 43. Before the workshop

Make sure:

- there is a facilitator;
- the scope/context is explicit;
- the right domain experts are present;
- the session is small enough to sustain attention.

## 44. During the workshop

Protect the conversation from common failure modes:

- implementation arguments too early;
- polishing wireframes;
- debates that consume the session;
- unanswered uncertainty that silently becomes an assumption;
- modeling a huge domain in one sitting.

Event Modeling is primarily a **communication technique**. The HCL file is valuable because it preserves and sharpens the shared model, not because textual syntax is inherently superior to a board.

---

# Part XIV — A 15-minute daily practice loop

## 45. Minute 0-2 — retrieval

From a blank page write:

```text
5 elements:
4 patterns:
4 anti-patterns:
6 workshop stages:
```

No notes.

## 46. Minute 2-5 — one contrast

Choose two patterns and state the difference in one sentence.

Examples:

- State Change vs State View
- Automation vs Translation

## 47. Minute 5-10 — HCL generation

Write one minimal workflow from memory.

Rotate:

- Monday: State Change
- Tuesday: State View
- Wednesday: Automation
- Thursday: Translation
- Friday: one success + one error scenario

## 48. Minute 10-13 — validator feedback

Run:

```text
emhcl validate practice.em.hcl
```

Do not immediately patch errors blindly. First predict why the validator complained.

## 49. Minute 13-15 — self-explanation

Answer aloud:

1. What business question does this slice answer?
2. Why is this the correct one of the four patterns?
3. What owns the Event data?
4. What would make this slice too large?
5. Which scenario would break first if my assumption were wrong?

---

# Part XV — Compact `.em.hcl` checklist

## 50. Catalog

- [ ] Every Event belongs to a `bounded_context`.
- [ ] Events are concrete past-tense facts.
- [ ] Shared ubiquitous-language data concepts use `field_type`.
- [ ] Aggregates model actual consistency boundaries rather than arbitrary entities.
- [ ] External systems/contexts are marked `external = true` where appropriate.
- [ ] Actors, teams, and systems have stable lower-snake-case identities.

## 51. Workflows

- [ ] Every workflow is one independently useful/testable slice.
- [ ] Workflow kind is exactly one of `state_change`, `state_view`, `automation`.
- [ ] Each Command has a reason.
- [ ] Each Read Model has one concrete `question`.
- [ ] An Automation consumes internal facts.
- [ ] A Translation is an `automation` that consumes at least one Event from a bounded context with `external = true`.
- [ ] Flows use valid element directions for the workflow kind.
- [ ] Each edge is expressed once.

## 52. References

- [ ] Relationships are unquoted traversals.
- [ ] Context-owned Events use `event.<context>.<event>`.
- [ ] Workflow-local elements use forms such as `command.<id>`.
- [ ] No dynamic/computed references, function calls, or interpolated references.

## 53. Fields

- [ ] Every `field` / `subfield` has an explicit `type`.
- [ ] `optional = true` means absence is valid, not merely inconvenient.
- [ ] `pii = true` is set where appropriate.
- [ ] `example` values match the declared type.
- [ ] `cardinality = "List"` is used only for list-valued data.

## 54. Scenarios

- [ ] Every important slice has scenarios.
- [ ] `when` cardinality matches the pattern (State Change and Automation, including Translation: exactly one; State View: none).
- [ ] At least one `then`.
- [ ] Happy path exists.
- [ ] Important error/business-rule path exists.
- [ ] State Change: When -> Command.
- [ ] State View: Given Event(s) -> Then Read Model (no `when`, no `query`).
- [ ] Automation (including Translation): machine action is modeled with Processor/Command targets.
- [ ] Semantic notes use `comment` blocks.

## 55. Workshop quality

- [ ] Unknowns are hotspots, not guesses.
- [ ] No unexplained left chair.
- [ ] No unexplained right chair.
- [ ] No unexplained bed.
- [ ] No shelf-like scenario imbalance.
- [ ] The model has exactly one `board` block.
- [ ] The `board` order still reads like the business story.
- [ ] Each workflow that the board omits is off-board on purpose.

---

# Part XVI — Current v0.10.0 boundaries

The current specification explicitly does **not** provide:

- `include` or `import` blocks;
- subfolders as part of a model;
- modules or name spaces;
- cross-folder references;
- one block split over several files;
- context-map syntax;
- JSON conversion / round-tripping;
- inferred causal relationships that were not authored;
- types or titles inferred from labels;
- story order from file names, block positions, chapters, or parts.
- a formula language. A `field_source` states its rule as prose.
- consistency reports inside `validate`. A tool compares lifecycles or dispatch assertions with the edges outside validation.

That matters when designing repository tooling. A folder is one model, and its IDs are global. If you need two models, use two folders. A reference cannot point from one folder model into another.

To move a v0.4.0 model to v0.5.0, run `emhcl migrate`. See [Migrating to v0.5.0](migrating-v0.4.md).

---

# Part XVII — Mastery test

## 56. Closed-book questions

Try these without looking up the answers.

1. Why is an Event different from a Command?
2. What single attribute makes Read Models more disciplined in `.em.hcl`?
3. Where are Events declared?
4. Why are Event references not strings?
5. What is the local reference form for a Command inside its workflow?
6. What is the fully qualified reference for `pet_added` in `pet_management`?
7. What is the difference between Automation and Translation?
8. What does the visual gear map to in HCL?
9. What is the left-chair smell?
10. What is the right-chair smell?
11. What is the bed smell?
12. What is the shelf smell?
13. How many `when` blocks must a State Change scenario contain?
14. What can a State Change `then` target?
15. What is the State View scenario shape, and how many `when` blocks does it contain?
16. When should an unknown become a hotspot?
17. What does `external = true` change semantically?
18. What does the `board` block let you avoid, and what happens to a workflow that the board omits?
19. What commands format a model and validate it with the strict profile?
20. Name three things the validator cannot replace human judgment about.

### Mastery criterion

You are ready to use this in real work when you can:

- answer at least ~16/20 from memory;
- create one State Change and one State View without documentation;
- distinguish Automation from Translation immediately;
- encode one success and one failure scenario;
- validate the file and understand the diagnostics rather than just fixing them mechanically.

---

# Part XVIII — Capstone

## 57. Build this from a blank file

Domain: subscription billing.

Facts:

- `Subscription Started`
- `Trial Ending Soon`
- external provider: `Payment Captured`
- `Subscription Activated`
- `Payment Failed`

Actors/systems:

- customer
- billing team
- external payment provider

Capabilities:

1. Customer starts a subscription.
2. Customer views subscription status.
3. The system reminds customers shortly before a trial ends.
4. An external payment capture is translated into activation of the subscription.

Your task:

1. Identify bounded contexts.
2. Declare Events.
3. Choose one of the four patterns for each capability.
4. Add Commands / Read Models / Screens / Processors.
5. Add at least one Read Model question per State View.
6. Add one success scenario to every workflow.
7. Add at least two error scenarios across the model.
8. Add one hotspot for a deliberately unresolved business rule.
9. Add one chapter that groups related workflows, and list every workflow on the `board` in business-time order.
10. Validate the file.

### Reflection

After it validates, ask:

- Is every workflow one business capability?
- Did I accidentally model UI layout instead of behavior?
- Did I put external-provider language inside my own context instead of translating it?
- Does every Read Model answer one clear question?
- Are the scenarios strong enough that another engineer or coding agent could implement the behavior without guessing?

---

# Appendix A — Four pattern templates

These templates omit optional titles and use only canonical flow spellings. Add each workflow to the `board` block of your model.

## State Change

```hcl
state_change "workflow_id" {
  screen "screen_id" {
    actor = actor.some_actor
    to    = [command.command_id]
  }

  command "command_id" {
    to = [event.context.event_id]
  }

  scenario "success" {
    when { command = command.command_id }
    then { event = event.context.event_id }
  }
}
```

## State View

```hcl
state_view "workflow_id" {
  readmodel "readmodel_id" {
    question = "What exact question does this answer?"
    from     = [event.context.event_id]
    to       = [screen.screen_id]
  }

  screen "screen_id" {
    actor = actor.some_actor
  }

  scenario "view_is_updated" {
    given { event = event.context.event_id }
    then  { readmodel = readmodel.readmodel_id }
  }
}
```

## Automation

```hcl
automation "workflow_id" {
  readmodel "readmodel_id" {
    question = "Which internal facts require action?"
    from     = [event.internal_context.event_id]
    to       = [processor.processor_id]
  }

  processor "processor_id" {
    to = [command.command_id]
  }

  command "command_id" {
    to = [event.internal_context.result_event]
  }
}
```

## Translation

A Translation uses the `automation` keyword. `external_context` must be a bounded context with `external = true`.

```hcl
automation "workflow_id" {
  readmodel "readmodel_id" {
    question = "Which external facts require translation?"
    from     = [event.external_context.external_event]
    to       = [processor.translator]
  }

  processor "translator" {
    to = [command.command_id]
  }

  command "command_id" {
    to = [event.internal_context.internal_event]
  }
}
```

# Appendix B — Sources and evidence behind this guide

## Event Modeling sources

- **Event Modeling Cheat Sheet**, Nebulit / eventmodelers.ai: https://eventmodelers.ai/cheatsheet/
- **Event Modeling Cheat Sheet PDF** supplied with this guide request.
- **Event Modeling HCL Specification v0.10.0** ([eventmodeling.hclspec.md](../eventmodeling.hclspec.md)) is the normative source for `.em.hcl` syntax, canonical flow, scenario rules, diagnostics, validation profiles, formatting, and typed IR behavior. This guide was first written against v0.2.0 and later updated.
- **Migrating to v0.2.0** informed the before/after authoring guidance. [Migrating to v0.5.0](migrating-v0.4.md) covers the current breaking change.
- The supplied `complete.em.hcl` was used as an executable reference for canonical flow and model structure.

## Learning-science sources retrieved through SciSpace

The learning structure uses conservative, well-supported findings rather than pop-neuroscience claims.

1. **Zepeda, C. D., Een, E., & Butler, A. C. (2024). _The Mnemonic Effects of Retrieval Practice_.** Oxford Research Encyclopedia of Education. DOI: `10.1093/acrefore/9780190264093.013.858`  
   - Retrieval practice improves long-term retention and transfer across many kinds of learners and materials.

2. **Jonsson, B., Wiklund-Hörnqvist, C., Stenlund, T., Andersson, M., & Nyberg, L. (2021). _A learning method for all: The testing effect is independent of cognitive ability_.** Journal of Educational Psychology. DOI: `10.1037/EDU0000627`  
   - Behavioral and fMRI evidence supports retrieval practice across cognitive-ability groups.

3. **_Distributed practice in verbal recall tasks: A review and quantitative synthesis_ (2006).** Psychological Bulletin. DOI: `10.1037/0033-2909.132.3.354`  
   - A major meta-analysis showing that spacing and desired retention interval interact; durable memory generally benefits from distributed practice.

4. **Firth, J., Rivers, I., & Boyle, J. (2021). _A systematic review of interleaving as a concept learning strategy_.** DOI: `10.1002/REV3.3266`  
   - Interleaving shows benefits for memory and transfer, especially when distinctions between categories/items are subtle.

5. **Renkl, A. (1999). _Learning mathematics from worked-out examples: Analyzing and fostering self-explanations_.** European Journal of Psychology of Education. DOI: `10.1007/BF03172974`  
   - Worked examples become substantially more useful when learners actively self-explain the solution steps.

6. **_The Power of Successive Relearning: Improving Performance on Course Exams and Long-Term Retention_ (2013).** Educational Psychology Review. DOI: `10.1007/S10648-013-9240-4`  
   - Successive relearning combines retrieval with spaced repetitions and improves durable learning.

---

# One-page memory summary

```text
EVENT MODELING
==============

5 ELEMENTS
Event       = fact that happened
Command     = intent we want to happen
Read Model  = answer derived from facts
Screen      = how an actor observes/acts
Gear        = machine reaction -> processor in HCL

4 PATTERNS
State Change = Screen/API -> Command -> Event
State View   = Event -> Read Model -> Screen
Automation   = internal Event -> RM/Processor -> Command -> Event
Translation  = external Event -> RM/Processor -> Command -> internal Event

6 WORKSHOP STAGES
1 Brainstorm events
2 Find the plot
3 Storyboard screens
4 Add input/output
5 Add ownership/swimlanes
6 Add scenarios

4 SMELLS
Left chair  = 1 Command -> many Events
Right chair = many Events -> 1 Read Model
Bed         = 1 Screen -> many Commands
Shelf       = scenarios concentrated in one slice

HCL RULES TO REMEMBER
- Events/field types/aggregates belong to bounded contexts.
- Workflow kinds are state_change/state_view/automation (Translation = automation with an external input Event).
- Relationships are unquoted typed traversals with ONE canonical edge spelling.
- Workflow-local source -> `to`; catalog Event source -> receiver `from`.
- Read Models require a concrete question.
- State Change: GIVEN* -> exactly one WHEN Command -> THEN Event/Error.
- State View: GIVEN Event+ -> NO WHEN -> THEN Read Model/Error.
- There is no Query concept or `query` target.
- Titles are optional and never derived; an absent title stays absent.
- Every field and subfield states its type.
- A Translation consumes an external Event; it is written as `automation`.
- Unknowns become hotspots.
- Exactly one board { workflows = [...] } sets story order. Omitted workflows are off-board. Files, chapters, and parts never order the model.
- Format: emhcl fmt -w <model.em.hcl>
- Validate: emhcl validate [--profile workshop|valid|strict] <model.em.hcl | folder>
- Migrate a v0.4.0 model: emhcl migrate [-w] <model.em.hcl | folder>

MOST USEFUL QUESTION
What happens next?
```
