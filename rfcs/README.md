# RFC Process

Use an RFC for every language change that affects valid source, validation,
canonical formatting, the typed IR, or compatibility.

## Proposal Format

Create `rfcs/NNNN-short-title.md` with these sections:

1. Summary and motivation.
2. Proposed normative language changes, including syntax and semantics.
3. Compatibility and migration from the current version.
4. Validation, formatter, and typed-IR impact.
5. Examples and acceptance tests.
6. Alternatives and unresolved questions.

## Lifecycle

RFCs begin as proposed. Once accepted, their normative content is merged into
`eventmodeling.hclspec.md`, the changelog is updated, and the implementation
repository receives matching validator, formatter, IR, example, and test
changes. Rejected and superseded RFCs remain in the repository as history.

The specification repository is the language authority. An implementation must
not introduce undocumented language behavior.

## Proposals

- [RFC 0003: Hotspot Resolution](0003-hotspot-resolution.md): proposed optional
  link to the decision that owns an answer, independent of open/resolved status.
  It depends on the decision records of v0.8.0 (RFC 0007, Part C).

## Accepted

- [RFC 0004: Uncoupled Authoring Controls](0004-uncoupled-authoring-controls.md)
  — accepted in v0.5.0: explicit field bindings, a partial board, chapter
  membership sets, layout-free files, literal titles, policy separate from the
  IR, and `translation` merged into `automation`.
- [RFC 0005: View Scenarios in Automations](0005-automation-view-scenarios.md):
  accepted in v0.6.0: view form scenarios for an automation, so that a to-do
  read model can be specified with Given/Then.
- [RFC 0006: API Screens](0006-api-screens.md): accepted in v0.7.0: a `kind`
  attribute (`"ui"` or `"api"`) on `screen`, and `api_endpoint` no longer a
  reason for a command under `EM404`.
- [RFC 0007: Method Facts in the Model](0007-method-facts.md): accepted in
  v0.8.0, all four parts: scenario cases, empty-history view scenarios,
  dispatch assertions, aggregate identity and lifecycles, evidence and decision
  records, hotspot kinds, field sources, and key flags on fields.
