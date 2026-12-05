# Contract: `scripts/installable` and the recipes that wait

## `scripts/installable <requirement>...`

Asks `uv`, afresh and installing nothing, whether the requirements
resolve from the release's index form.

| Exit | Means | Printed |
| --- | --- | --- |
| 0 | installable | nothing |
| 1 | not yet (the resolver's no; a listed file not yet served) | `installable: not yet: <the installer's reason>` |
| 2 | TestPyPI did not answer | `installable: TestPyPI did not answer: <the last lines>` |
| 3 | uv refused the question (not the race): a question it will not parse, or wrong usage. *Amended 2026-12-04 (T024):* no such version and a range no version meets are exit 1, waited on to the bound, as uv words them as it words TestPyPI's lag | `installable: refused: <the reason>` |

## `scripts/installable --floors`, `--ranges`, `--locked`

*Added 2026-12-04 (T006, T023).* Print the root manifest's floors on the
system's packages (`<name>==<floor>`), or `uv.lock`'s packages whose source
is TestPyPI (`<name>==<locked version>`); `--ranges` (added 2026-12-04, T026)
prints the root manifest's requirements on the system as written; in place of the requirements after
`--wait`, each is asked alone (`--no-deps`).

## `scripts/installable --wait <minutes> <requirement>...`

Asks every 30 seconds until two yes answers in a row: exit 0, saying
what it waited for. A line each time the reason changes. At the bound:
exit 1, the last reason (or that TestPyPI did not answer), and that
nothing changed. On a refusal: exit 3 at once.

*Amended 2026-12-04 (T029):* `--wait <minutes> --wrote <file>` is for a
caller that has already changed a file: at the bound the line says that
file was already rewritten instead of that nothing changed. `--wrote` is
never passed to uv; `--wrote` without a file, without a requirement, or
without `--wait` exits 3 and asks nothing.

## The recipes

| Recipe | Waits for | Bound | Then |
| --- | --- | --- | --- |
| `just lock` (new) | the root manifest's floors, `<name>==<floor>` | 10 min | `uv lock` |
| `just lock-upgrade` | the root manifest's ranges as written (`--ranges`; corrected 2026-12-04, T026); then, after the lock, the new lock's TestPyPI versions (T023), with `--wrote uv.lock`, so that wait's bound line says `uv.lock` was already rewritten (amended 2026-12-04, T029; `init`'s wait names no file) | 10 min each | `uv lock --upgrade`, then `uv sync --locked --all-extras` |
| `just init` | the lock's TestPyPI versions (`--locked`; amended 2026-12-04, T023) | 10 min | `uv sync --locked --all-extras` |
| `just release` | the root manifest's floors (`--floors`), before its bump and its `uv lock`; the lock's versions only through its `init` prerequisite (corrected 2026-12-04, T027) | 10 min | as today, up to the tag; its last line names `just published <version>` |
| `just published <version>` (new) | the package `==<version>` | 60 min | "published and installable", or at the bound "tagged and pushed; <package> not yet installable" |

Nothing retries a push, a tag, an upload or a commit.
