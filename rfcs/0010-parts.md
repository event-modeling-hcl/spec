# RFC 0010: Parts

## Status

Accepted for v0.10.0.

Vincent Vermersch proposed this feature and wrote its first implementation in
[pull request 9](https://github.com/event-modeling-hcl/eventmodeling-hcl/pull/9)
of the implementation repository, with the block name `storyline`. This RFC
keeps most of that design. Section 6 gives the reasons for the differences.

## 1. Summary and Motivation

A `chapter` groups workflows. A large model has many chapters, and v0.9.0 has
no level above them. The model behind the pull request has 80 workflows in 12
chapters. A reader of its diagram gets one flat list of 12 chapters.

This RFC adds a `part` block. A part groups chapters, as the parts of a book
do:

```hcl
part "care" {
  title    = "Care"
  chapters = [chapter.booking, chapter.treatment]
}
```

A part follows the rules of a chapter one level up. It owns a set of chapters.
It does not change the board, and it does not change a chapter.

## 2. Normative Language Changes

### 2.1 Syntax

`part` is a top-level block with one label.

| Attribute | Required | Value |
| --- | --- | --- |
| `title`, `description` | no | literal strings |
| `chapters` | yes | a non-empty list of `chapter.<id>` traversals |

```text
workshop_item = chapter | part | hotspot | evidence_source | evidence | decision
```

### 2.2 Rules

1. `chapters` is a set. The order of the list has no meaning.
2. A list without an entry is `EM005`.
3. A repeated entry in one part is `EM002`.
4. A chapter in several parts is `EM019`.
5. A chapter can be in no part. No profile reports it.
6. An entry of another form or kind is `EM101`. An entry that names no declared
   chapter is `EM102`. A part cannot list a part, so parts do not nest.
7. Parts have their own ID space. A duplicate part ID is `EM002`.
8. A part can live in any member file.
9. A part never changes the board, a chapter, an edge, or a scenario. The board
   and the chapters never change a part.

### 2.3 References

`chapter.<id>` is a new reference form. Only the `chapters` list of a part
accepts it. A chapter and a part are not attach targets, so `chapter.x` and
`part.x` in the `on` attribute of a record are `EM101`.

### 2.4 Order in a View

The board stays the only source of story order. A grouped view can show the
chapters under their parts. If it puts parts or chapters in story order, it
takes the order from the board: a chapter comes at the position of its first
board workflow, and a part comes at the position of its first chapter. A view
cannot take an order from a `chapters` list or from the position of a block.

## 3. Compatibility and Migration

This change is additive. A `part` block is `EM000` in v0.9.0, so no valid
v0.9.0 model contains one. Every valid v0.9.0 model stays valid, keeps its
meaning, and keeps its diagnostic codes and severities. No migration is
necessary, and `migrate` does not change.

A v0.9.0 implementation rejects `part`. Do not write it until the
implementation supports v0.10.0.

## 4. Validation, Formatter, and Typed-IR Impact

- **Validation:** `EM019` is new. `EM002` also covers a repeated entry in one
  part, and `EM005` also covers a part without a chapter. All three are core
  errors. There is no new judgment signal, and the profile table does not
  change.
- **Formatter:** the attribute order is `title`, `description`, then
  `chapters`. The formatter keeps the order of the list. A v0.9.0 file keeps
  the same output.
- **Typed IR:** the model gets a list `parts`, in byte order of IDs. Each part
  has `id`, `title`, `title_present`, `description`, and `chapters`. `chapters`
  is in chapter ID order. The list is absent or empty for a model without
  parts. No existing IR field changes.

## 5. Examples and Acceptance Tests

The model has the board `[register_pet, pet_directory, book_visit, treat_pet]`
and three chapters: `pet_records` with the first two workflows, `booking` with
`book_visit`, and `treatment` with `treat_pet`.

| Input | Result |
| --- | --- |
| A part with `[chapter.booking, chapter.treatment]` | Valid. `pet_records` is in no part and gets no diagnostic. |
| The same part with the list reversed | The same IR. |
| The board reversed | The story order reverses. Every part and every chapter keeps its members. |
| The part moved to another member file | The same IR and the same codes. |
| `chapters = []` | `EM005` |
| No `chapters` attribute | `EM000` |
| `[chapter.booking, chapter.booking]` | `EM002` |
| `chapter.booking` in two parts | `EM019` |
| Two parts with the same ID | `EM002` |
| `chapters = [workflow.book_visit]` or `chapters = [part.care]` | `EM101` |
| `chapters = [chapter.unknown]` | `EM102` |
| A hotspot with `on = part.care` or `on = chapter.booking` | `EM101` |
| A view in story order, with the part `care` before the part `registration` in ID order | The view shows `registration` first, because its chapter holds the first board workflow. |

## 6. Alternatives and Unresolved Questions

| Alternative | Verdict |
| --- | --- |
| An ordered `chapters` list, as in the pull request. | Rejected. The list is then a second source of story order. An edit of the group changes the sequence that a reader sees, and the board stays the same. |
| The name `storyline`. | Rejected. The [methodology guide](../guides/EVENT_MODELING_METHODOLOGY.md) uses it for a scenario narrative with ordered beats, and RFC 0007 section 2.6 uses it in that meaning. `part` is the word for a group of chapters in a book. |
| The name `section`. | Rejected. In a book, a section is a level below a chapter. |
| A `part = part.<id>` attribute on each chapter. | Rejected. It makes `EM019` unnecessary, because a chapter can name only one part. But a change of a group then edits the chapter block, and a reader must search every chapter to see one part. Chapters already list their workflows, so one direction for both levels is easier to learn. |
| Chapters inside chapters. | Rejected. `chapter` then has two meanings, cycles need a rule, and each tool that reads chapters must handle a tree. |
| `EM014` for a chapter in several parts. | Rejected. `EM014` is about workflows in chapters, and the two problems need different repairs. |
| `"part"` as a value of `concerns` on a hotspot, and parts as attach targets. | Not proposed. No need for them is known. Both can be added later without a break. |

There are no unresolved questions about the rules. The choice of a list on the
part is provisional on author effort. The measurement is in
`decision.chapter_groups` of the design model.

## 7. Axiomatic Design Impact

The branch is in [`design/17-parts.ad.hcl`](../design/17-parts.ad.hcl).

| Item | Change |
| --- | --- |
| `need.large_model_overview` | New. |
| `fr.part_grouping` | New level 1 requirement: parts group chapters without an effect on story order or on chapter membership. |
| `dp.part_membership` | New level 1 control: the `part` block with a membership set. |
| `decision.chapter_groups` | New. It holds the selected set and three rejected alternatives. |
| `constraint.additive_v0100`, `state.part_membership`, `module.part_projection` | New. |
| `dp.formatter_rules`, `dp.ir_sort_keys`, `context.accepted_edits` | They also name parts. |

These cells of the new pair are material. Every other cell is zero, with its
reason in the model.

| Requirement \ Control | Names | Board | Chapters | Parts |
| --- | :-: | :-: | :-: | :-: |
| `fr.typed_integrity` | X | 0 | 0 | 0 |
| `fr.board_story` | X | X | 0 | 0 |
| `fr.chapter_grouping` | X | 0 | X | 0 |
| `fr.part_grouping` | X | 0 | 0 | X |
| `fr.determinism` | X | X | X | X |
| `fr.problem_reports` | X | X | X | X |
| `fr.tool_model` | X | X | X | X |

The last three rows are the formatter and the IR order, the code registry, and
the IR shape. They follow each new control of the language, so they come last
in the design order. Level 1 stays decoupled.

The proposal of the pull request went through the same model. Its requirement
says that the diagram shows the chapters under their storylines "in story
order". Thus, the board has an effect on the storylines. Its ordered list has
an effect on the story order. `adhcl` reports level 1 as coupled, with a cycle
between the board and the list. A set removes the second effect and thus the
cycle.
