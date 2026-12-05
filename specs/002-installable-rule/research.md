# Research: the plugin's commands wait until what was just published can be installed

Measured on `feature/002-installable-rule` at `d9829c6`, 2026-12-04.

## R1. Where the plugin asks TestPyPI, and what for

| Place | Command | Asks for | The race |
| --- | --- | --- | --- |
| Moving the floor | an edit of the root manifest's floors, then `uv lock` | the system's packages at the new floor | the floor names a release published minutes before |
| `just lock-upgrade` | `uv lock --upgrade`, then `uv sync` | the newest the ranges allow | the newest may be listed but not installable; worse, the lock may silently keep an older one |
| CI, `just init` | `uv sync --locked --all-extras` | every locked package, the system's from TestPyPI | the commit that moved a floor is pushed at once |
| `just release` | `uv lock`, `just full-test` (its low end: `uv pip install --resolution lowest-direct`, the floors; its high end: a copy re-locked to the newest) | the floors; the newest | a release cut right after the system's |
| After the tag's push | the operator's `git push origin HEAD v<version>`; nothing waits | the plugin's package at the new version | the system's next lock or take asks at once |

The floors are the root manifest's ranges on the system's packages
(`pyproject.toml` ~39-67: the system's at `>=0.1.13.dev1`, the instance suite's two AWS packages at `>=0.1.17.dev1`); the packages' own
manifests name only the SDK, by `>=0.2`/`>=0.5` ranges long published,
and the `system[testing]>=0.1.11` test extra of the low end.

## R2. The question

**Decision**: a script of the plugin's own, `scripts/installable`,
asking what cs-image-system's `index-knows --installable` asks: `uv pip
install --dry-run --refresh --no-cache --color never --target <scratch>`
with the release's index form (TestPyPI first for the system's names,
PyPI for the rest, `--index-strategy unsafe-first-match`), for the
requirements given. Exit 0 installable; 1 not yet (the resolver's no, a
listed file answering 404); 2 TestPyPI not answering; 3 uv refusing the
question (a requirement it cannot parse, a conflict no index can cure),
reported at once (FR-004). The markers that tell them apart are uv's own
wordings, as cs-image-system's script reads them (its `NOT_YET`,
`UNREACHABLE`).

*Amended 2026-12-04, at convergence (T024):* "a conflict no index can
cure" is not exit 3. uv words a version that does not exist, and a range no
version meets, as it words TestPyPI's lag ("No solution found", exit 1), so
they answer 1 and a wait asks again to its bound, then says the installer's
reason, as cs-image-system's `index-knows` does. Exit 3 is a question uv
will not parse (a requirement it cannot read, a flag it lacks) and wrong
usage of the script.

**Rationale**: one question, the installer's own, asked afresh; the
family reads nothing from another repository (FR-002), so it carries its
own copy of the question, about 60 lines.

**Alternatives rejected**: asking the JSON API whether the version is
listed (that is the question that raced); calling cs-image-system's
script from a sibling checkout (Constitution VIII's "nothing reads
another repository's checkout").

## R3. The wait

**Decision**: `scripts/installable --wait <minutes> <requirement>...`
asks every 30 seconds until two consecutive yes answers, saying a new line
each time the installer's reason changes (the package it names); exit 1
at the bound naming the last reason, or that TestPyPI did not answer;
exit 3 at once on a refusal. Nothing it waits on has changed anything.

## R4. Where the wait is put

- **Locks** (`just lock`, new, for a floor move; `just lock-upgrade`):
  wait for the root manifest's floors, each as `<name>==<floor>`, ten
  minutes, then lock. Read from the manifest, never restated.
- **CI's install** (`just init`): the same floors, ten minutes, before
  `uv sync --locked`. Locally the answer is yes at once, so the wait
  costs one ask and the second ask's 30 seconds; see D2.
*Amended 2026-12-04, at convergence (T023, T026, T028):* `just init`
waits on `uv.lock`'s TestPyPI versions (`--locked`, each
`<name>==<locked version>`), what it installs, not the floors; a local
run costs one interval (32.0 s measured). `just lock-upgrade` waits on the
manifest's ranges as written (`--ranges`) before it locks, and on the new
lock's versions before it syncs. Every wait asks each package alone
(`--no-deps`).

- **The release** (`scripts/release`): the floors before its `uv lock`,
  ten minutes; then, as before, it tags. Its last line names the new
  recipe the operator runs after the push.
- **After the tag's push** (`just published <version>`, new): the
  plugin's package at the version, sixty minutes; it says "published and
  installable" only after two yes answers, or at the bound that the
  release is tagged and pushed and which package is not yet installable.

## R5. Tests

`tests/tooling/test_installable.py`: the script under a stand-in `uv` on
the `PATH` that records its arguments and answers as told (the pattern of
cs-image-system's `tests/test_index_knows.py`): the question's form; yes,
no, unreachable and refusal told apart; the wait's two-in-a-row, its
reason lines, its bound and its refusal at once; `just published`'s
requirements. No call to TestPyPI (SC-003).
