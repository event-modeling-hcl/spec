# Contributing

This repository defines the Event Modeling HCL language. The [Go
implementation](https://github.com/event-modeling-hcl/eventmodeling-hcl)
enforces it.

## Design First

The Axiomatic Design model in [`design/`](design/) is the design record of the
language. It states the functional requirements (FRs), the design parameters
(DPs) that give them, the influence of each DP on each FR, and the decisions
with their rejected alternatives. The specification is the normative text of
that design.

A language change is a change to
[`eventmodeling.hclspec.md`](eventmodeling.hclspec.md) that affects valid
source, validation, canonical formatting, the typed IR, or compatibility. Every
language change goes through the design model before the specification
changes. Do the steps in this order:

1. Propose the change in an RFC. The RFC states its Axiomatic Design impact
   (see the [RFC process](rfcs/README.md)).
2. Update the model in `design/`: the FRs and their criteria, the DPs, each
   influence cell with its mechanism or the reason for its zero, the decisions
   with their candidates, and the scenarios. Add a `source` block for a new RFC
   or specification version.
3. Run `make design-check`. Repair the model until `adhcl` reports no errors.
   Do not change the design only to silence a finding.
4. Commit the design change.
5. Change `eventmodeling.hclspec.md`, `CHANGELOG.md`, the examples, and the
   guides. If the specification text does not agree with the model, go back to
   step 2.
6. Run `make check`.

A design change adds a fact to the model. An edit of comments or whitespace, a
move of blocks, and a pure deletion do not count. When a change removes a
language rule, record the reason in the model, for example as a rejected DP in
a decision.

The design change and the specification change can be in one commit. The
design change must not come after the specification change. Put both in one
pull request.

## Checks

Install [`adhcl`](https://github.com/axiomatic-design-hcl/adhcl) with
`make adhcl-install` (needs Go), then use these targets:

| Target | What it checks |
| --- | --- |
| `make design-check` | `adhcl validate --context context.accepted_edits design` reports no errors, and a `source` in `design/` cites the version in the first line of the specification. |
| `make design-first` | Each commit since the branch left `BASE` (default `origin/main`), and then the working tree: a change to the specification has a change to `design/*.ad.hcl` in the same commit or an earlier one. |
| `make gate-test` | The tests of the design-first gate in `scripts/`. |
| `make check` | All three checks. CI runs this target on each pull request and on each push to `main`. |
| `make hooks` | Installs a `commit-msg` hook that runs the design-first check on each new commit. |

`adhcl` warnings do not fail `design-check`. They record known gaps in the
evidence and the criteria of the model.

[`design/60-expectations.ad.hcl`](design/60-expectations.ad.hcl) states the
class of each set of sibling requirements, for example `decoupled`.
`design-check` fails if a set has another class. A new requirement or control
without its influence cells makes its set `unresolved`, so state the cells in
the same change. A new set needs its own `expect` block. If a true cell changes
a class, update the `expect` block and give the reason in the pull request.

Do not skip the hook with `git commit --no-verify`. CI runs the same check.

## Changes That Do Not Change the Language

A change to the specification that does not change the language does not need
a design change. Examples are a typo, a broken link, or new wording with the
same meaning. Add this trailer to the commit message, with a reason:

```text
Design-Impact: none (fix a typo in the scenario section)
```

`make check` also checks your uncommitted changes, which have no commit message
yet. Give it the same value:

```sh
make check DESIGN_IMPACT="none (fix a typo in the scenario section)"
```

The variable covers only the uncommitted changes. The commit still needs the
trailer.

Reviewers reject the trailer on a commit that affects valid source,
validation, canonical formatting, the typed IR, or compatibility. A new
specification version always needs a design change, because `design-check`
compares the versions.

## Pull Requests

- Keep each pull request on one change. Unrelated cleanup goes in a separate
  pull request.
- Update `CHANGELOG.md` for each change to the language or its proposals.
- Make sure that `make check` passes before you ask for a review.
