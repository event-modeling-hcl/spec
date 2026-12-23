# Agent Instructions

Read [CONTRIBUTING.md](CONTRIBUTING.md) before you change this repository.

- Change the Axiomatic Design model in `design/*.ad.hcl` before
  `eventmodeling.hclspec.md`. Never change the language in the specification
  first. Use the `axiomatic-software-design` skill for the design decision and
  the `adhcl` skill for the `.ad.hcl` syntax.
- Use the `Design-Impact: none <reason>` trailer only for a specification
  commit that does not change the language.
- Run `make check` after your last edit. Do not use `--no-verify`. If you have
  uncommitted specification edits that do not change the language, run
  `make check DESIGN_IMPACT="none <reason>"`.
