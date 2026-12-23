# Level 2 branches under the profile policy (RFC 0004 DP5) and the canonical
# order rules (RFC 0004 DP9). Source: RFC 0004 section 6.3.

# ---------------------------------------------------------------------------
# Policy: two children of DP5
# ---------------------------------------------------------------------------

fr "signal_severity" {
  alias     = "RFC 0004 FR5.1"
  parent    = dp.profile_policy
  statement = "Each judgment signal has the severity that the profile states."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "profile_severity" {
    statement = "Each judgment code `EM401` to `EM406` has the severity of the selected profile. `workshop` gives info. `valid` gives warning. `strict` gives error for `EM404` and `EM406`, and warning for the other codes."
    origin    = "source"
    cites     = [source.rfc_0004, source.spec]
  }
}

dp "severity_map" {
  alias          = "RFC 0004 DP5.1"
  controls       = [fr.signal_severity]
  responsibility = "The profile severity map for the judgment codes `EM401` to `EM406` in the profiles `workshop`, `valid`, and `strict`."
  decision       = "selected"
  owns_state     = [state.policy_status]
  origin         = "source"
  cites          = [source.rfc_0004, source.spec]
}

fr "policy_isolation" {
  alias     = "RFC 0004 FR5.2"
  parent    = dp.profile_policy
  statement = "The profile never changes core validity or the IR."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "core_unchanged" {
    statement = "A model without core errors always gives the typed IR, under every profile. A strict-profile error rejects policy and still makes `validate` fail."
    origin    = "source"
    cites     = [source.rfc_0004, source.changelog, source.spec]
  }
}

dp "read_only_policy" {
  alias          = "RFC 0004 DP5.2"
  controls       = [fr.policy_isolation]
  responsibility = "A read-only severity mapping and a construction gate for the IR that reads core validity only."
  decision       = "selected"
  origin         = "source"
  cites          = source.rfc_0004
}

influence {
  from             = [dp.severity_map]
  to               = fr.signal_severity
  effect           = "material"
  mechanism        = "The map assigns one severity to each judgment code in each profile."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.read_only_policy]
  to               = fr.policy_isolation
  effect           = "material"
  mechanism        = "Policy has no write path to the core result. The IR gate reads core errors only."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from    = [dp.read_only_policy]
  to      = fr.signal_severity
  effect  = "none"
  because = "The position of policy does not choose a severity."
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.severity_map]
  to      = fr.policy_isolation
  effect  = "none"
  because = "A map edit cannot reach the IR, because the read-only policy gives policy no write path."
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

# ---------------------------------------------------------------------------
# Determinism: two children of DP9
# ---------------------------------------------------------------------------

fr "stable_formatting" {
  alias     = "RFC 0004 FR9.1"
  parent    = dp.canonical_order
  statement = "Two formatting passes match, and formatting changes no IR."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "two_passes_match" {
    statement = "A second `fmt` pass gives identical bytes."
    origin    = "source"
    cites     = source.rfc_0004
  }

  criterion "no_ir_change" {
    statement = "The IR of a formatted file equals the IR of the file before formatting."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "formatter_rules" {
  alias          = "RFC 0004 DP9.1"
  controls       = [fr.stable_formatting]
  responsibility = "Whitespace and attribute-order rules for each file. The formatter keeps block order, scenario steps, board lists, chapter lists, part lists, field order, and traversal text. It never moves blocks between files, never writes a derived or effective value, and never expands the `fields` list."
  decision       = "selected"
  owns_state     = [state.replacement_text]
  origin         = "source"
  cites          = [source.rfc_0004, source.rfc_0007, source.spec]
}

fr "ordered_ir" {
  alias     = "RFC 0004 FR9.2"
  parent    = dp.canonical_order
  statement = "Equivalent inputs give identical ordered IR."
  origin    = "source"
  cites     = source.rfc_0004

  criterion "identical_order" {
    statement = "Two loads of equivalent inputs give IR collections in the same order."
    origin    = "source"
    cites     = source.rfc_0004
  }
}

dp "ir_sort_keys" {
  alias          = "RFC 0004 DP9.2"
  controls       = [fr.ordered_ir]
  responsibility = "IR sort keys: byte order of qualified IDs, board order for the story, and source order for steps, fields, and explicit lists. Off-board workflows are in byte order of their IDs. Chapter membership is in workflow ID order, and part membership is in chapter ID order. Field sources are in byte order of the target reference text."
  decision       = "selected"
  owns_state     = [state.normalized_ir]
  origin         = "source"
  cites          = [source.rfc_0004, source.spec]
}

influence {
  from             = [dp.formatter_rules]
  to               = fr.stable_formatting
  effect           = "material"
  mechanism        = "Fixed whitespace and attribute-order rules give one text, and the rules keep every list and block order."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from             = [dp.ir_sort_keys]
  to               = fr.ordered_ir
  effect           = "material"
  mechanism        = "Fixed sort keys give one order for each IR collection."
  mechanism_source = "source"
  cites            = source.rfc_0004
}

influence {
  from    = [dp.ir_sort_keys]
  to      = fr.stable_formatting
  effect  = "none"
  because = "The formatter does not read IR order."
  under   = context.accepted_edits
  cites   = source.rfc_0004
}

influence {
  from    = [dp.formatter_rules]
  to      = fr.ordered_ir
  effect  = "none"
  because = "Formatting keeps every list and block order, so the IR keys see the same input. Probe P6 of the v0.4.0 analysis showed this, and RFC 0004 keeps the formatter rules that P6 tested."
  under   = context.accepted_edits
  cites   = [source.rfc_0004, source.analysis_v040]
}
