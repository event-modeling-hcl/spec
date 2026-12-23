# Changelog

All notable changes to this project are documented in this file.

## [Unreleased]

## [v0.10.0] - 2026-12-23

v0.10.0 implements RFC 0010 (Parts). It is additive. Every valid v0.9.0 model
stays valid, keeps its meaning, and keeps its diagnostic codes and severities.
No migration is necessary.

### Added

- A `part` block groups chapters ([RFC 0010](rfcs/0010-parts.md)). Its
  `chapters` list is a set of `chapter.<id>` traversals. A part does not change
  the board or a chapter. Vincent Vermersch proposed the feature.
- `EM019`: a chapter is in several parts.
- The typed IR holds `parts`, in byte order of their IDs.
- [`examples/parts.em.hcl`](examples/parts.em.hcl): a model with three chapters
  in two parts.

### Changed

- `EM002` also covers a repeated chapter in one part, and `EM005` also covers a
  part without a chapter.

## [v0.9.0] - 2026-12-23

v0.9.0 implements RFC 0011 (Error Kinds). It is additive. Every valid v0.8.1
model stays valid, keeps its meaning, and keeps its diagnostic codes and
severities. No migration is necessary.

### Added

- `error_kind`, an optional attribute of a scenario step whose target is
  `error`: a stable name for the refusal, next to the reason that a person
  reads ([RFC 0011](rfcs/0011-error-kinds.md)). gklijs proposed it in
  [issue 1](https://github.com/event-modeling-hcl/spec/issues/1).
- The typed IR field `error_kind` of a scenario step, and its place in the
  formatter order, directly after `error`.
- [`examples/error-kinds.em.hcl`](examples/error-kinds.em.hcl) shows two
  refusals of one command.

### Changed

- `EM003` also covers an `error_kind` value that is not lower snake case.
- `EM304` also covers `error_kind` on a step with another legal target.

## [v0.8.1] - 2026-12-23

v0.8.1 is a patch release. It changes one judgment signal and one typed IR
value, and it states rules that already applied. Core validity does not change:
every valid v0.8.0 model stays valid. No migration is necessary.

### Added

- The [Axiomatic Design model](design/) of the language. Each language change
  updates this model before the specification, and `make check` enforces the
  order (see [CONTRIBUTING.md](CONTRIBUTING.md)).

### Changed

- `EM405` (shelf) needs two or more scenarios in the model
  ([RFC 0009](rfcs/0009-shelf-signal-minimum.md)). A model with exactly one
  scenario no longer gets this signal. Core validity does not change.
- The typed IR of a hotspot holds its effective `status`: `"open"` when the
  source omits it.

### Clarified

These rules already apply. The specification now states them as the design model
does.

- `EM401`, `EM402`, and `EM403` appear at two or more connections.
- `EM404` accepts only `external_trigger = true`, not `external_trigger = false`.
- `EM405` counts a view form scenario like each other scenario.
- A repeated field name is `EM002`.
- The issuer of a command is the source of its incoming flow edge.
- The `EM303` detail for a view form scenario names both `automation` forms.
- The list of semantic attributes is closed, and presentation data changes no
  edge, scenario, semantic field, or judgment signal.
- `fmt` does not overwrite a file with a syntax error.

### Proposals

- [RFC 0003](rfcs/0003-hotspot-resolution.md) now proposes a hotspot
  `resolution` reference to a decision record of v0.8.0, rather than copied
  answer text. Status stays independent. The proposal now states its Axiomatic
  Design impact. This is not part of the released language.
- [RFC 0008](rfcs/0008-field-facts-and-step-examples.md) proposes definitions
  for six attributes that the implementation accepts and the specification does
  not define: `optional`, `generated`, `pii`, `mapping`, `schema`, and
  `examples`. This is not part of the released language.

## [v0.8.0] - 2026-11-06

v0.8.0 implements all four parts of RFC 0007 (Method Facts in the Model). It is
additive. Every valid v0.7.0 model stays valid, keeps its meaning, and keeps
its diagnostic codes and severities. No migration is necessary.

### Added

- Scenario `case`: a closed list of command cases and read model cases. A case
  from the wrong group is `EM304`.
- `empty_history = true` on a `state_view` scenario or an `automation` view
  form scenario: a view before any event, with no `given` step.
- Dispatch assertions: a `then` command step in an `automation` action form
  scenario whose `when` step targets a processor, and `expect_no_dispatch`.
  New core codes `EM304` and `EM305`.
- Aggregate `identity` and core code `EM018`.
- A top-level `lifecycle` block with `state`, `transition`, and
  `invalid_transition` blocks, and core code `EM017`.
- Top-level `evidence_source`, `evidence`, and `decision` records, and one set
  of attach targets for `hotspot`, `evidence`, and `decision`.
- Hotspot `kind`, `category`, `options`, and `concerns`.
- Field references (`<element>.field.<name>`, with nested subfields), the
  workflow-local `field_source` block, and core code `EM202`.
- `correlation_key` and `deduplication_key` on `field` and `subfield`.
- New typed IR fields, with exact JSON keys, and a formatter order for each new
  attribute.
- [`examples/method-facts.em.hcl`](examples/method-facts.em.hcl) uses all four
  parts.

### Changed

- Core codes are `EM000` to `EM305`. `EM007`, `EM101`, `EM301`, and `EM303`
  cover the new constructs.
- `creates_aggregate` states that at least one successful outcome creates a
  stream.
- The learning guide teaches the new constructs.
- The typed IR of every hotspot holds its effective kind in `hotspot_kind`,
  `"question"` when `kind` is omitted. Every other new IR field is absent or
  empty in a v0.7.0 model.

## [v0.7.0] - 2026-11-03

v0.7.0 implements RFC 0006 (API Screens). Core validity does not change: every
v0.6.0 model without core errors has no core errors. One judgment signal
changes; see `EM404` below.

### Added

- A definition of `screen`: the interface of the modeled system at one step of
  a workflow. A page that offers several actions is several screens.
- An optional `kind` attribute on `screen`, `"ui"` (default) or `"api"`. An API
  screen is the request that a client sends (`screen.to -> command`) or the
  response that a client reads (`readmodel.to -> screen`). Another string is
  `EM008`, a non-string value is `EM007`, and `kind` on another block is
  `EM000`.
- The typed IR holds the effective kind of each screen in the semantic field
  `screen_kind`.
- [`examples/api-screens.em.hcl`](examples/api-screens.em.hcl) shows an API
  request screen and an API response screen.

### Changed

- `EM404` no longer accepts `api_endpoint` as the reason for a command. A
  command needs an incoming flow or `external_trigger = true`. A command whose
  only reason is `api_endpoint` gets a warning in the `valid` profile and an
  error in the `strict` profile. Migrate it by adding an API screen that names
  the actor and flows to the command.
- `fmt` sorts a screen `kind` first in the semantic configuration group. It
  never adds or removes `kind`.
- The command synopsis lists `validate --format text|json` and
  `fmt [-w | --check] <model.em.hcl | folder>`. These options come from emhcl
  RFC 0001 (Machine-Readable Tool Contracts). No language rule changes.
- The learning guide replaces "API-triggered commands" with API screens.

## [v0.6.0] - 2026-11-02

v0.6.0 is additive (RFC 0005, View Scenarios in Automations). Every v0.5.0
model remains valid and keeps its meaning. No migration is needed.

### Added

- View form scenarios in an `automation`. A scenario without a `when` step has
  one or more event `given` steps and one or more `then` steps. Each `then`
  step targets a read model of the same automation, or an error. It specifies
  a to-do list, including an empty list with `expect_empty_list = true`.
- The Scenarios section gives the productions `action_scenario` and
  `view_scenario`, and states that the count of `when` steps selects the form.
- [`examples/automation-todo-list.em.hcl`](examples/automation-todo-list.em.hcl)
  shows an automation with a to-do list, an action form scenario, and two view
  form scenarios.
- The learning guide (section 21) and the methodology guide explain the two
  forms of an `automation` scenario.

### Changed

- `EM301` and `EM303` also apply to the form of an `automation` scenario. A
  view form scenario without a `given` step is `EM301`. A view form `given`
  read model or `then` event is `EM303`. A view form `then` read model of
  another workflow (`readmodel.<workflow>.<id>`) is `EM101`.
- The typed IR has no new field. A consumer derives the form: an `automation`
  scenario without a `when` step is a view form scenario.

## [v0.5.1] - 2026-10-31

### Clarified

- The Grammar section names its notation (EBNF in the style of ISO/IEC
  14977). The `bounded_context` and `scenario` productions now use the
  repetition braces that the rules always required: a body holds zero or more
  of the listed items, not exactly one.
- The Scenarios section states the scenario rules for each workflow kind as
  EBNF productions. The rules do not change, and steps may appear in any order.

## [v0.5.0] - 2026-10-30

v0.5.0 is a breaking revision (RFC 0004, Uncoupled Authoring Controls). Each
authoring concern has its own control. A v0.4.0 model does not load under
v0.5.0 rules; `migrate` converts it without changing its meaning.

### Added

- Required top-level `board { workflows = [...] }` block. It is the only
  source of story order. A workflow that the board omits is off-board: it is
  valid, has no diagnostic, and appears in the IR off-board set in ID order.
- `EM015` for a missing or repeated `board` block and `EM016` for a workflow
  that the board lists twice. Both are errors in every profile.
- IR edges whose source is a catalog event carry the `external` value of the
  event's context. A translation is an automation with an external edge.
- `migrate [-w]` converts a v0.4.0 model: it writes the board in the old
  effective order, explicit field types, explicit titles, and `automation` for
  `translation`.
- A complete diagnostic registry in the specification, with definitions of the
  bed, left-chair, right-chair, and shelf signals.
- [Migration guide](guides/migrating-v0.4.md) for v0.4.0 models.

### Changed

- Every `field` and `subfield` requires `type`. A missing type is `EM009` in
  every profile. Name inference is removed.
- Titles are literal text. An omitted title is absent in the IR and is never
  derived from the label.
- Chapters are membership sets. Their list order has no meaning, they can live
  in any member file, and a repeated entry is `EM002`. `EM014` applies to every
  model.
- File layout has no meaning. One-file and folder models use identical rules.
  The IR orders catalog items, chapters, hotspots, workflow elements, and
  scenarios by ID, and workflows by the board.
- An `automation` may consume external events.
- The judgment profile assigns severity only. A model without core errors
  always yields the typed IR; a strict-profile error rejects policy and still
  makes `validate` fail.
- Clarified hotspot status semantics: omission means `open`, and only open
  hotspots emit `EM406`. Resolution preserves the question and attachment.

### Removed

- The `translation` workflow keyword.
- `EM006` (chapter source-order range), `EM011` and `EM012` (translation and
  automation externality), `EM013` (chapters in several files), and `EM407`
  (workflow outside every chapter). These codes are never reassigned.

### Fixed

- Current tooling instructions use the shipped `emhcl` executable.
- Clarified that an explicit empty title differs from omission, and that
  migration rejects the retired v0.4.0 chapter-rule violations.
- Corrected RFC 0004's independence assessment: selected authoring controls
  are locally diagonal; semantic reference and validation dependencies remain
  decoupled. Regrouping requirements is not a global independence proof.

## [v0.4.0] - 2026-10-07

v0.4.0 is an additive revision. A model can be a folder of `.em.hcl` files.
Every v0.3.0 document stays valid and keeps its meaning.

### Added

- Folder models (RFC 0002): a model path can be a folder. Every `.em.hcl` file
  directly in the folder is part of the model. Files are sorted by name, and
  references and IDs are global across files.
- `EM013` for chapters declared in several files of a multi-file model.
- `EM014` for a workflow listed by several chapters in a multi-file model.
- `EM407` for a workflow outside every chapter in a multi-file model. It is
  info in `workshop`, a warning in `valid`, and an error in `strict`.
- New `Multi-file Models` section with the rules for folder members, merging,
  identity, chapters, and ordering.

### Changed

- Model order is file name order, then source order inside each file.
- `EM002` names the first declaration as `file:line:column`.
- The contiguous source-order chapter rule (`EM006`) applies to one-file models
  only. In a multi-file model, chapters set the workflow order.
- Diagnostics name the file of the source they point at.
- The typed IR orders `Workflows` by chapters, then by model order for
  unchaptered workflows, in a multi-file model.
- The specification no longer says that a model is one document. It still does
  not define cross-folder references, modules, JSON conversion, context maps,
  or inferred causality.

## [v0.3.0] - 2026-09-07

v0.3.0 is an additive revision. A `field` block may omit `type` and infer the
same-named `field_type`, and a `fields` list declares several typed fields at
once. Every v0.2.0 document stays valid.

### Added

- Field shorthand (RFC 0001): a `field` block may omit `type` and infer the
  same-named `field_type`, resolved in the owning `bounded_context` for event
  and subfield fields and by unique document-wide name for workflow-element
  fields.
- `fields = [field_type.<...>]` list shorthand on events, workflow elements,
  tables, and scenario steps.
- Normative statement that `screen`, `command`, `readmodel`, `processor`,
  `table`, and scenario steps carry `field` blocks and the `fields` list.

### Changed

- `field.type` is optional on a plain `field` block; a `field_type` declaration
  still requires an explicit built-in `type`.
- The formatter orders the `fields` list with the semantic group, before `from`
  and `to`.

## [v0.2.0] - 2026-09-05

v0.2.0 is a breaking redesign for native HCL authoring. Models written for v0.1.0
were not compatible.

### Added

- Context-owned `aggregate`, `field_type`, and canonical `event` contracts.
- Direct `state_change`, `state_view`, `automation`, and `translation`
  workflow blocks.
- Typed HCL traversal references with scope, kind, and resolution checks.
- Native workflow-local `scenario` blocks with pattern-specific
  Given/When/Then targets.
- Reusable top-level actors, teams, and systems; screen actor references and
  bounded-context/workflow ownership.
- Contiguous `chapter` ranges and attachable `hotspot` questions.
- Complete workflow statuses from the Event Modeling cheat sheet.
- Warning diagnostics for commands without a visible reason and the bed, left
  chair, right chair, and shelf modeling smells.
- Explicit read-model questions and external-context translation validation.
- Stable `EMxxx` diagnostic codes and workshop, valid, and strict validation
  profiles.
- `fmt` command with idempotent HCL whitespace and canonical attribute ordering.
- `internal/model.Load`, a validation-gated typed IR with effective titles,
  normalized source-to-target edges, and semantic/presentation separation.
- Canonical flow and typed IR ADR, plus migration instructions.

### Changed

- Block labels use lower snake case so every identity is traversal-safe.
- Source order replaces explicit slice and scenario ordering attributes.
- Workflow element IDs are scoped to their owning workflow.
- A single `field` block accepts either a built-in type string or a reusable
  `field_type` traversal.
- Flows use `from` and `to`; event participation is derived from these links
  and scenario targets.
- Native HCL examples are checked against their effective field type and
  cardinality.
- All shipped examples now use the v0.2.0 syntax.
- Flow edges have one canonical spelling; reverse forms fail validation.
- State View scenarios use one or more event `given` steps followed by `then`
  read-model steps, with no `when`.
- Titles are optional and derived from labels in the typed IR when absent.

### Removed

- Generic `slice` blocks, `slice_type`, and redundant element `type` values.
- Slice-local event declarations and transitional `event_ref` blocks.
- Transitional `field_ref`, `inbound`, and `outbound` constructs.
- Legacy `specification`, `linked_id`, and step-type bookkeeping.
- Derived `index`, `spec_row`, and `slice_name` attributes.
- The unused vendored JSON schema and golden JSON reference fixture.
- Reverse `command.from`, `screen.from`, `processor.from` (from read models),
  and processor-to-command `command.from` flow spellings.
- The `query` scenario target.

## [v0.1.0] - 2026-09-02

- Initial native HCL Event Modeling Specification release.
- Strict `eventmodeling-hcl validate <model.em.hcl>` validator with
  source-located diagnostics.
- Go 1.25+ support and Linux, macOS, and Windows release archives.
- Slice-local events and a one-to-one representation of the upstream JSON
  schema.
