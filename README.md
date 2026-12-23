# Event Modeling HCL Specification

The authoritative specification for Event Modeling HCL v0.10.0, a native HCL
language for expressing Event Modeling workflows as validated source files.

This repository defines the language. The [Go implementation](https://github.com/event-modeling-hcl/eventmodeling-hcl)
provides the `emhcl` validator, formatter, and typed IR that enforce
and consume it.

## Start Here

- [Normative specification](eventmodeling.hclspec.md): grammar, references,
  canonical flow, scenarios, validation, and compatibility.
- [Learning guide](guides/learning-event-modeling-hcl.md): practice-first
  material for learning Event Modeling while authoring `.em.hcl`.
- Migration guides: [v0.4.0 to v0.5.0](guides/migrating-v0.4.md) with
  `emhcl migrate`, and [older models to v0.2.0](guides/migrating-v0.2.md).
  v0.6.0 is additive, so a v0.5.0 model needs no migration. v0.7.0 keeps core
  validity; a command whose only reason is `api_endpoint` needs an API screen
  to clear `EM404` (see the specification's Compatibility section). v0.8.0 is
  additive, so a v0.7.0 model needs no migration. v0.8.1 is a patch, so a
  v0.8.0 model needs no migration. v0.9.0 is additive, so a v0.8.1 model needs
  no migration. v0.10.0 is additive, so a v0.9.0 model needs no migration.
- [Decision records](adrs/README.md): historical language-design decisions.
- [Examples](examples/README.md): complete, independently valid models for the
  three workflow patterns, a translation, a combined appointment/weather
  model, a model that uses the method facts of v0.8.0, a model with the
  error kinds of v0.9.0, and a model with the parts of v0.10.0.
- [Axiomatic Design analysis](axiomatic-design-analysis.md): the v0.4.0
  coupling analysis that motivated RFC 0004.
- [Axiomatic Design model](design/): the FRs, DPs, influences, and decisions
  of the current language. Every language change updates this model before
  the specification.
- [RFC process](rfcs/README.md): how language changes are proposed and adopted.
- [Contributing](CONTRIBUTING.md): the design-first order and `make check`.
- [Changelog](CHANGELOG.md): language history.

## Validate an Example

Install the CLI from the implementation repository, then run:

```text
emhcl fmt -w examples/state-change.em.hcl
emhcl validate examples/state-change.em.hcl
```

The specification is licensed under [Apache-2.0](LICENSE). Event Modeling
concepts are informed by the upstream [Event Modeling
Specification](https://github.com/dilgerma/event-modeling-spec) and Martin
Dilger's [Event Modeling Cheat Sheet](https://eventmodelers.ai/cheatsheet/).
