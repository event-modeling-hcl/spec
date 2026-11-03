# RFC 0006: API Screens

## Status

Accepted for v0.7.0. The normative rules are merged into the v0.7.0
specification. "Current" in this RFC means v0.6.0. A v0.6.0 implementation
rejects the `kind` attribute with `EM000`, as it rejects every unsupported
attribute.

## 1. Summary and Motivation

A command needs an issuer. An issuer is the element that decides to send the
command. In Event Modeling, a screen is the issuer when a person decides, and a
processor is the issuer when the system decides. The modeling kit of the
Eventmodelers Build Kits states the rule as: a command is "Issued by exactly one
SCREEN or AUTOMATION".

v0.6.0 has no issuer element for a command that a client program sends through
an API. Authors write `api_endpoint` on the command and leave out the screen.
`EM404` accepts `api_endpoint` as the reason for the command. The model then has
no issuer. It also has no actor for the command, because only a screen can name
an `actor`.

The Event Modeling sources treat an API as a second form of the same element.
The [cheat sheet on eventmodeling.org](https://eventmodeling.org/posts/event-modeling-cheatsheet/)
calls this element a trigger: "It can be a user via a UI or it can be a some
external piece of software calling our public API." It also says: "Describe it
via a simple wireframe or the route of an http endpoint." The
[Eventmodelers JSON schema](https://github.com/dilgerma/event-modeling-spec)
has one `SCREEN` element type and an `apiEndpoint` attribute on each element.

This RFC makes three changes:

1. It defines a screen as the interface of the system at one step.
2. It adds an optional `kind` attribute to `screen`, with the values `"ui"` and
   `"api"`.
3. It removes `api_endpoint` from the reasons that `EM404` accepts.

The name `screen` stays. A screen is not the whole user interface, and it is
not a component. It is one state of the interface at one step of the story. The
[article "What is Event Modeling"](https://eventmodeling.org/posts/what-is-event-modeling/)
says: "There are no screens that appear above one another as we need to
capture each change in the system state as a separate vertical slice."
eventmodeling.org, the Eventmodelers JSON schema, and TEML all use the word
"screen". A new name changes no rule, and it breaks every model.

## 2. Proposed Normative Language Changes

### 2.1 Definition of a screen

Add this text to the section "Workflow Patterns and Canonical Flow":

> A `screen` is the interface of the modeled system at one step of a workflow.
> It shows what one actor sees or sends at that step. A page that offers
> several actions is several screens, one for each action. The `kind` of a
> screen states the form of the interface.

### 2.2 The `kind` attribute

`kind` is an optional semantic attribute of `screen`. Its value is one of these
strings:

| Value | Meaning |
| --- | --- |
| `"ui"` | A state of a user interface. A person uses it directly. |
| `"api"` | A request to an API, or a response from an API. A client program calls it. |

When `kind` is omitted, its effective value is `"ui"`. The typed IR stores the
effective value. The formatter never writes `kind`.

The validator reports these errors:

| Source condition | Diagnostic |
| --- | --- |
| `kind` has a string value other than `"ui"` or `"api"` | `EM008` |
| `kind` has a value that is not a string | `EM007` |
| `kind` is on a block that is not a `screen` | `EM000` |

An API screen uses the same flow edges as a UI screen. The edge table does not
change:

| Workflow | Edge | Meaning for an API screen |
| --- | --- | --- |
| `state_change` | `screen.to -> command` | The request that a client sends. |
| `state_view` | `readmodel.to -> screen` | The response that a client reads. |

`EM201` and `EM401` apply to both kinds without change.

### 2.3 `actor` and `api_endpoint` on an API screen

`actor` on an API screen names the actor that calls the API. This actor is a
person who uses a client outside the model, or a partner system that makes the
decision. `api_endpoint` on an API screen is the address of the request or the
response, for example `"POST /pets"`. Both attributes stay optional, as on a UI
screen.

The following rule is modeling guidance. The validator does not enforce it. A
fact that another system reports, for example a payment webhook, is not an API
screen. Model the fact as an event of an `external = true` bounded context, and
translate it with an `automation`. Work that the system starts without a caller
is a `processor`.

### 2.4 `EM404`

Replace the `EM404` row of the diagnostics table:

| Code | Kind | Condition |
| --- | --- | --- |
| `EM404` | judgment | A command has no reason: no incoming flow and no `external_trigger`. |

`api_endpoint` stays a legal attribute of a command. It records where the code
receives the command. It is no longer a reason for the command. The profile
severities of `EM404` do not change.

### 2.5 Attribute lists

In "Workflow Patterns and Canonical Flow", the sentence "a screen may name an
`actor`" becomes "a screen can name an `actor` and a `kind`". In "Semantic and
Presentation Attributes", `kind` joins the list of semantic attributes.

The EBNF grammar does not change, because it does not list attributes.

## 3. Compatibility and Migration

Core validity does not change. A v0.6.0 model without core errors has no core
errors under v0.7.0. `kind` is new and optional. A screen without `kind` keeps
its v0.6.0 meaning, because the effective value is `"ui"`.

One judgment signal changes. A command whose only reason is `api_endpoint` now
gets `EM404`. The `valid` profile reports a warning, and the `strict` profile
reports an error. A model that passed `--profile strict` under v0.6.0 can fail
it under v0.7.0.

The models in the implementation repository give evidence for the effect. All
three commands with `api_endpoint` in `examples/` already have an incoming edge
from a screen: `complete.em.hcl`, `pet-clinic/10-register-pet.em.hcl`, and
`pet-management-detailed.em.hcl`. `external_trigger` appears only in
`testdata/`. Thus the examples keep their diagnostics.

To migrate a command that has only `api_endpoint`, the author adds an API
screen. The screen names the actor and carries the route. Tools must not do
this automatically, because a tool cannot know the actor. Section 5.3 shows the
change.

A v0.6.0 implementation rejects `kind` with `EM000`. Authors need an
implementation of v0.7.0 before they write it.

## 4. Validation, Formatter, and Typed-IR Impact

### Validation

The attribute rule for `screen` adds `kind` as an enum with the values `"ui"`
and `"api"`. The `EM404` rule stops reading `api_endpoint`. It reads only the
incoming flow edges and `external_trigger`. No diagnostic code is added.

### Formatter

`kind` sorts first in the semantic configuration group, with `question` and
`type`. The formatter never adds `kind` and never removes it. Formatting stays
idempotent.

### Typed IR

Each screen element gets the effective kind in its semantic fields. The IR key
must not be `kind`, because the IR element object already uses `kind` for the
block kind (`"screen"`). This RFC proposes the key `screen_kind`. Other
elements have no value for it.

A change of `kind` is a change of the screen. `emhcl diff` reports it as a
changed element of its workflow.

### Interchange

The Eventmodelers JSON schema has no field for the kind. Export writes an API
screen as a `SCREEN` with `apiEndpoint`. It writes a warning that `kind` has no
equivalent, as it does today for `external_trigger`. Import writes no `kind`.
Thus an HCL to JSON to HCL round trip loses `kind = "api"`. The JSON round trip
stays stable, because the JSON never holds the kind. Section 6 lists the
inference from `apiEndpoint` as an open question.

The flow copy in `import.go` does not change, because the flow edges do not
change.

### Renderer

A diagram can draw an API screen in a different way from a UI screen, for
example with its route in place of a wireframe. This specification does not
define the drawing.

### Agent Skill and Guides

Change rule 20 of the implementation architecture guide applies, because the
condition of `EM404` changes. The same change must update the agent skill.
These texts state that `api_endpoint` replaces a screen, and they must change:

1. `references/language-v0.6.md` of the skill, the command reason rule and its
   checklist entry.
2. `references/methodology.md` and `references/patterns.md` of the skill, the
   rule "API: `api_endpoint` on the command, no fake screen".
3. `guides/learning-event-modeling-hcl.md` in this repository, the section
   "API-triggered commands".

Implementation acceptance requires matching validator, formatter, IR,
interchange, renderer, skill, example, and regression-test changes. These
changes are outside this specification-only proposal.

## 5. Examples and Acceptance Tests

The following snippets show the proposal. The current CLI rejects them.

### 5.1 A command sent through an API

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

### 5.2 A read model served through an API

```hcl
state_view "pet_directory" {
  readmodel "pets" {
    question = "Which pets does the clinic know?"
    from     = [event.clinic.pet_registered]
    to       = [screen.pets_response]
  }

  screen "pets_response" {
    kind         = "api"
    api_endpoint = "GET /pets"
    actor        = actor.clinic_staff
  }
}
```

### 5.3 Migration of a command without an issuer

Before. v0.6.0 accepts this command without a diagnostic. v0.7.0 reports
`EM404`.

```hcl
state_change "add_pet" {
  command "add_pet" {
    api_endpoint = "POST /owners/{ownerId}/pets"
    to           = [event.pet_management.pet_added]
  }
}
```

After. The API screen is the issuer and names the actor.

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

### 5.4 Acceptance tests

| Source condition | Required result |
| --- | --- |
| A screen without `kind` | Valid. The IR has `screen_kind = "ui"`. |
| A screen with `kind = "api"` | Valid. The IR has `screen_kind = "api"`. |
| A screen with `kind = "ui"` | Valid. Same IR as a screen without `kind`. |
| `kind = "rest"` | `EM008`. |
| `kind = true` | `EM007`. |
| `kind` on a `command`, `readmodel`, or `processor` | `EM000`. |
| An API screen with two commands in `to` | `EM401`, as for a UI screen. |
| A command with only `api_endpoint` | `EM404`. |
| A command with an incoming screen edge and `api_endpoint` | No `EM404`. |
| A command with `external_trigger = true` | No `EM404`, as today. |
| `fmt` of a screen without `kind` | No `kind` in the output. |
| `fmt` of a screen with `kind` | `kind` sorts first in the semantic group. Output is idempotent. |
| Export of an API screen | A `SCREEN` with `apiEndpoint`, and a warning about `kind`. |
| Every v0.6.0 model without core errors | No core errors. |
| Every model in `examples/` | The same diagnostics as under v0.6.0. |

## 6. Alternatives and Axiomatic Design Analysis

### Needs, Requirements, and Controls

This analysis covers the issuer branch of a command, not the whole language.
The criteria are design targets, not measured results.

| Need | Functional requirement and acceptance criterion | Design parameter |
| --- | --- | --- |
| N1: Trace each command to the place where someone decides | FR1: Each command that a person or a client sends has one issuer element. The issuer is the source of an incoming flow edge. | DP1: The edges `screen.to -> command` and `processor.to -> command` |
| N1 | FR2: The issuer names one actor. | DP2: `actor` on the screen |
| N2: Tell a user interface from an API | FR3: A consumer reads the form of the interface from the IR, without a heuristic. | DP3: `kind` on the screen |
| N2 | FR4: The model records the address of the interface: a route for an API, a wireframe or a prototype for a user interface. | DP4: `api_endpoint`, `prototype`, and `screen_image` |
| N1 | FR5: The validator reports a command without an issuer. | DP5: The `EM404` rule over incoming edges and `external_trigger` |

Constraints: every v0.6.0 model keeps its core validity, the language gets no
new block kind or keyword, and the Eventmodelers JSON schema does not change.

### Independence Axiom

| Functional requirement | DP1: Edges | DP2: Actor | DP3: Kind | DP4: Address | DP5: EM404 |
| --- | --- | --- | --- | --- | --- |
| FR1: Issuer | X | 0 | 0 | 0 | 0 |
| FR2: Actor | X | X | 0 | 0 | 0 |
| FR3: Form | 0 | 0 | X | 0 | 0 |
| FR4: Address | 0 | 0 | X | X | 0 |
| FR5: Report | X | 0 | 0 | 0 | X |

The matrix is lower triangular, so the mapping is decoupled. The author sets
the edge first, then the actor, then the kind, then the address. The validator
reads the result.

Each entry off the diagonal has one cause. FR2 depends on DP1, because the
actor is on the screen that the edge selects. FR4 depends on DP3, because the
kind decides whether the address is a route or a picture. FR5 depends on DP1,
because `EM404` reads the incoming edges.

Two zeros carry the design. FR1 does not depend on DP3, because both kinds issue
commands through the same edge. FR5 does not depend on DP4, because `EM404` no
longer reads `api_endpoint`. In v0.6.0 that entry is `X`. A route on a command
then decides whether the command has a reason, and FR5 cannot detect a missing
issuer.

Cross-boundary effects: the validator owns acceptance. The agent skill copy must
follow it (change rule 20). The interchange does not carry FR3, so the kind does
not survive JSON. This is a residual loss, not a coupling.

### Alternatives

| Alternative | Assessment against the same requirements |
| --- | --- |
| Keep v0.6.0 | Fails FR1 and FR2 for a command with only `api_endpoint`. FR5 cannot report the gap. |
| Add `actor` to `command` | Meets FR2, but FR2 gets two controls that can disagree. FR1 stays unmet. |
| Add a new `endpoint` element | Meets FR3. Each issuer rule (`EM201`, `EM401`, `actor`) exists twice. The JSON schema has no type for it, and it adds a keyword. |
| Add a new element and rename `screen` | Same as the line above. The rename changes no entry of the matrix and breaks every model. |
| Name the attribute `type` | Rejected. `type` already means the type of a `field`, a `subfield`, and a `field_type`. |
| `kind` on `screen` | Recommended. Meets FR1 to FR5 within the constraints. |

### Information Axiom and Evidence Limits

There are no measured success probabilities for these alternatives. Do not
assign a numerical information score. The recommendation is provisional.

These residual risks remain:

1. An author can model a webhook as an API screen. Section 2.3 gives guidance,
   but the validator cannot tell a decision from a reported fact.
2. The kind does not survive a round trip through JSON.
3. The word `kind` already names the block kind in the Language Principles and
   in the IR. Readers can confuse the two meanings.

Test these risks with authors before acceptance. Rewrite one workflow of
`examples/pet-clinic` with an API request and an API response, and make sure
that authors read the result correctly.

### Open Questions

1. Is `kind` the right name? Other names are `interface` and `channel`. They do
   not collide with the block kind.
2. Does a command with two or more incoming issuer edges need a judgment
   signal? `EM407` is retired, so a new signal gets `EM408`. This change needs
   its own RFC.
3. Can a `processor` name an `actor`? Then a system issuer also carries an
   actor.
4. Can import set `kind = "api"` for a `SCREEN` with `apiEndpoint`? A UI screen
   can also carry `apiEndpoint`, so the inference is not exact.
5. Does an API screen without `api_endpoint` need a judgment signal?
