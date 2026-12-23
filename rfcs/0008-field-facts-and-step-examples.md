# RFC 0008: Field Facts and Step Examples

## Status

Proposed. Not part of Specification v0.8.0.

## 1. Summary and Motivation

The implementation accepts six attributes that the specification does not
define: `pii`, `generated`, `optional`, `mapping`, and `schema` on fields, and
`examples` on scenario steps. The [RFC process](README.md) says that an
implementation must not introduce undocumented language behavior.
[RFC 0007](0007-method-facts.md) found five of them and left the decision to
the language owners: specify them, or remove them.

The attributes are in use. The example models of the implementation and of the
method plugin use all six. `examples` has more than 200 uses there. The
[learning guide](../guides/learning-event-modeling-hcl.md) teaches `optional`
and `pii`. The upstream interchange schema has the five field attributes.

Without a definition, two consumers of the implementation disagree. If a
`field_type` states `pii = true` and a field of that type states `pii = false`,
the JSON export uses the value of the field, and the diagram uses the value of
the type.

This RFC defines the six attributes. They state facts for readers and tools.
They add no rule that compares one part of the model with another part.

## 2. Proposed Normative Language Changes

### 2.1 Field Facts

These attributes are optional on `field`, `subfield`, and `field_type`,
wherever these blocks appear.

| Attribute | Value | Meaning |
| --- | --- | --- |
| `optional` | Boolean | `true`: the field can have no value. `false`: the field always has a value. |
| `generated` | Boolean | `true`: the system fills the value, for example a new identifier, the current time, or the acting user. No person enters it. |
| `pii` | Boolean | `true`: the value is personal data. |
| `mapping` | String | Import metadata: the source of the value, as an imported JSON model names it. This is the name of an upstream field, for example `"returnTime"`, or the title of an upstream element. |
| `schema` | String | Import metadata: the schema that an imported JSON model gives for a structured value, for example `"PetName"`. |

```hcl
field_type "owner_email" {
  type     = "String"
  optional = true
  pii      = true
}
```

The following rules apply:

1. No validation rule reads a field fact after the check of its value kind.
   A field fact adds no diagnostic, no judgment signal, no flow edge, and no
   scenario requirement.
2. The validator infers no field fact from a name, a type, or an edge.
3. `mapping` and `schema` keep the text of an imported model, so that an export
   can write it back. The validator does not resolve or parse them. Do not add
   them to a new model. State a source with `field_source`, and state the
   structure of a value with `subfield` blocks.
4. A `fields` list entry states no field fact. Use a `field` block.
5. `generated = true` is not a source link. It never marks a value that a person
   enters. A value that a read model calculates needs a `field_source` with its
   rule in `description`.

### 2.2 The Effective Value

A field whose `type` is a `field_type` traversal can state a fact that the
`field_type` also states. The effective value is the first of these values:

1. the value that the field states, also `false` or an empty string,
2. the value that the `field_type` states,
3. no value for `mapping` and `schema`, and `false` for the Booleans.

A tool that shows, exports, or compares a field fact uses the effective value.

```hcl
field_type "contact_name" {
  type = "String"
  pii  = true
}

# In an event: the name of a public office is not personal data.
field "office_name" {
  type = field_type.contact_name
  pii  = false
}
```

The effective `pii` of `office_name` is `false`.

### 2.3 Step Examples

`examples` is an optional attribute of a `given`, `when`, or `then` step. Its
value is a list of objects. Each object states the example values of one
occurrence of the step target. Each key is a field name, and each value is a
constant.

```hcl
given {
  event    = event.shop.item_added
  examples = [{ item_id = 7, quantity = 2 }, { item_id = 9, quantity = 1 }]
}
```

The following rules apply:

1. The list can be empty. An empty list states no example.
2. The validator does not compare a key with the fields of the step target,
   and it does not compare a value with a field type.
3. `examples` does not change the number of steps. A step with two objects is
   still one step.

## 3. Compatibility and Migration

This proposal is additive. Under the v0.8.0 text, each of the six attributes is
an unsupported attribute (`EM000`), so no valid v0.8.0 model contains one. Every
valid v0.8.0 model stays valid and keeps its meaning and its diagnostics.

A model that uses the attributes with the current implementation stays valid.
No migration is necessary.

Review `generated` after an import. In the JSON models of the Eventmodelers
canvas, it means that a value starts at this element. It thus also marks input
of a person and calculated values. In this language, only the system fills such
a value. `import` copies the flag and cannot see the difference.

## 4. Validation, Formatter, and Typed-IR Impact

### Validation

A value of the wrong kind is `EM007`. This includes `null`, a string for a
Boolean, and an `examples` value that is not a list of objects. An `examples`
value that is not constant, for example a reference, is `EM000`. No new code is
necessary. The implementation follows these rules now.

### Formatter

The attributes belong to the semantic configuration group. The order is:

| Block | Order |
| --- | --- |
| `field`, `subfield`, `field_type` | `cardinality`, `mapping`, `schema`, `type`, `generated`, `id_attribute`, then the key flags of a field, `optional`, `pii`, `technical_attribute`, `example` |
| Scenario step | `examples`, directly before `expect_empty_list` |

This is the current output of the implementation, so no formatted file changes.

### Typed IR

A field, a subfield, and a field type get the keys `optional`, `generated`,
`pii`, `mapping`, and `schema`. A scenario step gets the key `examples` with
the values as written. The IR holds the stated value of each declaration. It
omits a key only if the source omits the attribute. The IR does not hold the
effective value.

Two changes of the implementation are necessary:

1. The IR omits a stated `false` and a stated empty string now. A consumer
   then cannot calculate the effective value.
2. The diagram shows `pii` if the field or its type states `true`. It must use
   the effective value.

## 5. Examples and Acceptance Tests

The column "Now" states the result of the current implementation.

| Case | Expected | Now |
| --- | --- | --- |
| Each field fact with a value of the right kind, on a `field`, a `subfield`, and a `field_type` | Valid, and no signal | Same |
| `pii = "yes"`, `optional = "no"`, `generated = 1`, `mapping = 3`, or `schema = true` | `EM007` | Same |
| `pii = null` | `EM007` | Same |
| `examples = [{ a = 1 }, {}]` or `examples = []` | Valid | Same |
| `examples = { a = 1 }`, `examples = [1]`, or `examples = "x"` | `EM007` | Same |
| `examples = [{ a = actor.x }]` | `EM000` | Same |
| An `examples` key that is no field of the target | Valid | Same |
| `pii = true` on a `field_type`, and `pii = false` on its field | The IR holds both values. The effective value is `false`. | The IR omits `false`. The diagram uses `true`. |

## 6. Alternatives and Unresolved Questions

| Alternative | Verdict |
| --- | --- |
| Remove all six attributes. | Rejected. More than 250 lines of the example models use them, and the method plugin needs `generated` and `pii`. |
| Remove `mapping` only. | Rejected by the language owner. An import then loses the text. RFC 0007 rejected `mapping` strings as field sources, and that decision stays: `field_source` alone states a source. |
| Compare the keys and values of `examples` with the target fields. | Not proposed. It can make a model invalid that the implementation accepts now. |

The following questions are open:

1. `id_attribute` and `technical_attribute` can also be on a field and on its
   type. The JSON export uses the rule of section 2.2 for them too. Must the
   specification state it?
2. Must `import` write a `field_source` instead of `mapping`? It can do this only
   if the text names exactly one field on a canonical edge.

### Evidence for the Meanings

| Attribute | Source |
| --- | --- |
| `mapping` | The skill `eventmodeling-information-completeness` of the Eventmodelers modeling kit: `mapping: "<sourceFieldName>"` for a renamed field, and `mapping: "<EventTitle>"` for one upstream element. The language reference of the emhcl plugin: "Keep them in an imported file, but do not add new ones." |
| `schema` | The API reference of the same kit: `Custom` is a "structured/nested value — use with `subfields` or `schema`". That `schema` is only metadata here follows from the same rule of the plugin. |
| `generated`, `pii` | The HCL binding of the emhcl plugin, sections H2 and H8. |
| `optional` | The learning guide: "Fields are required by default." |

The method plugin gives each field exactly one origin. A field with
`generated = true` that is also the target of a `field_source` is thus a finding
of a method review. It is not an error of the language.

## 7. Axiomatic Design Impact

The model in [`design/`](../design/) holds this proposal as an alternative that
is not selected: the candidate `rfc_0008` of `decision.stated_fact_lists`.

| Fact in `design/` | Role |
| --- | --- |
| `dp.extended_fact_lists` | The proposed control of `fr.stated_facts`. It holds the lists of v0.8.0 and the six attributes. |
| `fr.field_facts`, `dp.field_fact_attributes` | Section 2.1 and section 2.2 |
| `fr.step_values`, `dp.step_example_list` | Section 2.3 |
| `dp.lists_without_undocumented`, `dp.lists_without_mapping` | The rejected alternatives of section 6 |

The two children are independent: neither control writes the attributes of the
other.

The material cells of `dp.extended_fact_lists` at level 1 are the cells of
`dp.semantic_attributes`. The six attributes add no new material cell, because
no rule reads them. Their places in the formatter and in the IR fall under the
existing cells for `fr.determinism` and `fr.tool_model`, and their value kinds
under the cell for `fr.problem_reports`.

If this RFC is accepted, do these steps in `design/` before the specification
changes:

1. Select the candidate `rfc_0008` in `decision.stated_fact_lists`. Set the
   three proposed controls to `selected`, and `dp.semantic_attributes` to
   `superseded`.
2. Move the v0.8.0 attributes to a child control of `dp.extended_fact_lists`,
   because a control with children cannot be a leaf of the module table.
3. Repeat the level 1 cells of `dp.semantic_attributes` for
   `dp.extended_fact_lists`, and add an `expect` block for the new scope.
4. Assign the new leaf controls to modules, and translate section 5 into
   scenarios.
5. Add the six attributes to the criterion `facts_readable_from_ir` of
   `fr.tool_model`, because this requirement alone says what the IR holds.
6. Add a source for the new specification version, and change the title of
   `source.rfc_0008`.
