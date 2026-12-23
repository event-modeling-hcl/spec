# Examples

Each `.em.hcl` file directly in `examples/` is a complete v0.10.0 model that
validates independently. Each folder is one complete model that validates as a
whole. Read the smallest pattern examples first, then use the
appointment/weather model to see patterns composed in one domain.

| File | Pattern | Demonstrates |
| --- | --- | --- |
| `state-change.em.hcl` | State Change | Screen to command to event. |
| `state-view.em.hcl` | State View | Event to read model to screen, with a Given/Then scenario. |
| `api-screens.em.hcl` | State Change, State View | An API request screen issues a command, and an API response screen reads a read model. Both use `kind = "api"`. It needs an implementation of v0.7.0. |
| `automation.em.hcl` | Automation | Internal event to processor to command to event. |
| `automation-todo-list.em.hcl` | Automation | A to-do read model between the event and the processor. View form scenarios show when an item enters the list and when the completion event removes it. It needs an implementation of v0.6.0. |
| `translation.em.hcl` | Translation | An `automation` whose input event belongs to an external context, translated into an internal event. |
| `appointment-weather.em.hcl` | Combined | Appointment scheduling, calendar views, weather automation, and external translation. |
| `appointment-weather-split/` | Folder model | The combined example split into one folder: catalog, board and chapters, and one file per workflow. File names have no meaning; the `board` sets the story order. |
| `method-facts.em.hcl` | Combined | The method facts of v0.8.0: scenario cases, an empty-history view scenario, dispatch and no-dispatch assertions, aggregate identity, a lifecycle, field sources, key flags, evidence, a decision, and hotspot kinds. It needs an implementation of v0.8.0. |
| `error-kinds.em.hcl` | State Change | Two refusals of one command. Each error step has a reason for people and an `error_kind` for software. It needs an implementation of v0.9.0. |
| `parts.em.hcl` | Combined | Three chapters in two parts. The board alone sets the story order. It needs an implementation of v0.10.0. |

Format and validate any example with:

```text
emhcl fmt -w examples/<name>.em.hcl
emhcl validate examples/<name>.em.hcl
```

A folder is one model. Validate it with `emhcl validate examples/appointment-weather-split/`.
