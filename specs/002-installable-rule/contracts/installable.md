# Contract: `scripts/installable` and the recipes that wait

## `scripts/installable <requirement>...`

Asks `uv`, afresh and installing nothing, whether the requirements
resolve from the release's index form.

| Exit | Means | Printed |
| --- | --- | --- |
| 0 | installable | nothing |
| 1 | not yet (the resolver's no; a listed file not yet served) | `installable: not yet: <the installer's reason>` |
| 2 | TestPyPI did not answer | `installable: TestPyPI did not answer: <the last lines>` |
| 3 | uv refused the question (not the race) | `installable: refused: <the reason>` |

## `scripts/installable --wait <minutes> <requirement>...`

Asks every 30 seconds until two yes answers in a row: exit 0, saying
what it waited for. A line each time the reason changes. At the bound:
exit 1, the last reason (or that TestPyPI did not answer), and that
nothing changed. On a refusal: exit 3 at once.

## The recipes

| Recipe | Waits for | Bound | Then |
| --- | --- | --- | --- |
| `just lock` (new) | the root manifest's floors, `<name>==<floor>` | 10 min | `uv lock` |
| `just lock-upgrade` | the same | 10 min | `uv lock --upgrade` |
| `just init` | the same | 10 min | `uv sync --locked --all-extras` |
| `just release` | the same, before its `uv lock` | 10 min | as today, up to the tag; its last line names `just published <version>` |
| `just published <version>` (new) | the package `==<version>` | 60 min | "published and installable", or at the bound "tagged and pushed; <package> not yet installable" |

Nothing retries a push, a tag, an upload or a commit.
