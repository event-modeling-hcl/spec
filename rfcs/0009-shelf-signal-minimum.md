# RFC 0009: Shelf Signal Minimum

## Status

Accepted. The release version is open. The specification contains the change
after v0.8.0.

## 1. Summary and Motivation

The signal `EM405` (shelf) reports a model that specifies only one of its
workflows with scenarios. Under v0.8.0, it also appears when the whole model
has exactly one scenario. The first scenario of each model is always in one
workflow, so this signal says nothing about an uneven spread. An author cannot
prevent it, because no second scenario exists yet.

This RFC adds a minimum: `EM405` needs two or more scenarios in the model.

The implementation has had this minimum since its v0.2.0 rules
(`validateShelfSmell` in `internal/validator/smells.go`). The specification
never stated it. This RFC removes the difference.

## 2. Normative Language Change

`EM405` appears if all of these conditions are true:

1. The model has two or more workflows.
2. The model has two or more scenarios.
3. One workflow holds every scenario, and the other workflows hold none.

A view form scenario of an `automation` counts like each other scenario.

## 3. Compatibility and Migration

Core validity does not change. A model with two or more workflows and exactly
one scenario loses its `EM405` signal. No other model changes its diagnostics.
A `decision` with `signal = "EM405"` stays valid. No migration is necessary.

## 4. Validation, Formatter, and Typed-IR Impact

The condition of `EM405` changes. Its severity in each profile does not change.
The formatter and the typed IR do not change. The implementation needs no
change.

## 5. Examples and Acceptance Tests

Each model has the workflows `a` and `b`, except the last one.

| Scenarios in `a` | Scenarios in `b` | `EM405` |
| --- | --- | --- |
| 0 | 0 | No |
| 1 | 0 | No (v0.8.0: yes) |
| 2 | 0 | Yes, on `a` |
| 1 | 1 | No |
| 2, and the model has no workflow `b` | | No |

## 6. Alternatives and Unresolved Questions

| Alternative | Verdict |
| --- | --- |
| Keep the v0.8.0 text and change the implementation. | Rejected. The first scenario of each model with several workflows then gives a signal that the author cannot prevent. |
| A higher minimum, or a share of the workflows. | Rejected. No evidence supports another number. Two is the smallest number that can be spread over two workflows. |

There are no unresolved questions about the rule.

## 7. Axiomatic Design Impact

- `fr.scenario_spread_signal`: the criterion `reports_one_sided_scenarios` gets
  the minimum.
- `dp.scenario_spread_rule`: the responsibility gets the minimum.
- `decision.shelf_minimum` records the rejected alternative
  `dp.shelf_without_minimum`.
- No influence cell changes. The rule reads the scenario counts, as before.
