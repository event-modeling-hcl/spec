# The expected class of each sibling scope.
#
# `adhcl validate` fails if a scope has another class. A new requirement or
# control without its influence cells makes the scope unresolved, and thus it
# fails `make check`. State the missing cells. Do not remove the expectation
# and do not change its class only to silence the error (CONTRIBUTING.md).
#
# The classes hold for the stated cells. Most cells are inferences, so a class
# here is no evidence that the cells are correct.

expect "language" {
  scope          = design.event_modeling_hcl
  classification = "uncoupled"
}

expect "explicit_controls" {
  scope          = dp.explicit_controls
  classification = "decoupled"
}

expect "pattern_grammar" {
  scope          = dp.pattern_grammar
  classification = "decoupled"
}

expect "scenario_tables" {
  scope          = dp.scenario_tables
  classification = "decoupled"
}

expect "profile_policy" {
  scope          = dp.profile_policy
  classification = "uncoupled"
}

expect "canonical_order" {
  scope          = dp.canonical_order
  classification = "uncoupled"
}
