# Implementation Plan: The plugin's commands wait until what was just published can be installed

**Branch**: `feature/002-installable-rule` | **Date**: 2026-12-04 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/002-installable-rule/spec.md`

## Summary

One question, the installer's own: `scripts/installable` asks `uv`,
afresh and installing nothing, whether requirements resolve from the
release's index form, and tells yes, not yet, TestPyPI silent and a
refusal apart; `--wait` asks every 30 seconds until two yes answers in a
row, within a bound, saying what it waits for (research R2, R3). The
locks (`just lock`, new, and `just lock-upgrade`), CI's install
(`just init`) and the release's own lock wait first for the root
manifest's floors on the system; a new `just published <version>` waits,
after the tag's push, until the plugin's package at the version
can be installed (R4).

*Amended 2026-12-04, at convergence (T023, T026, T028):* `just lock` and
the release's lock wait for the floors; `just lock-upgrade` waits for the
manifest's ranges as written (`--ranges`, the newest each allows) before
it locks, and for the new lock's TestPyPI versions before it syncs;
`just init` waits for the lock's TestPyPI versions (`--locked`), not the
floors (D2, D5).

## Technical Context

**Language/Version**: Python 3.13 (the scripts); the Justfile (bash)
**Primary Dependencies**: none new; `uv`
**Storage**: none
**Testing**: pytest through `just test`; `tests/tooling/test_installable.py`
under a stand-in `uv` on the `PATH`
**Target Platform**: the operator's machine (the release, the locks) and
GitHub's runners (CI)
**Project Type**: the plugin's release tooling
**Performance Goals**: an ask is a few seconds; locally, `just init`
waits one interval (D2)
**Constraints**: nothing reads another repository's checkout; nothing
retries a push, tag, upload or commit; no package's code changes, so no
version moves
**Scale/Scope**: one new script, four recipes, `scripts/release`'s two
places, the CI install, their tests, `docs/RELEASING.md` and the README

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | How the plan meets it | Result |
| --- | --- | --- |
| I. Purpose first | The operator who releases; a plugin author | Pass |
| II. Acceptance is executable | The script and the waits under a stand-in in `just test`; the next floor move and release (SC-001, SC-002) | Pass |
| III. Nothing irreversible | Only TestPyPI is asked; nothing reaches Okta or OPA, and the tests not even TestPyPI (FR-008) | Pass |
| IV. The emission | No emission changes | Pass |
| V. Public | No secret; the index addresses are public | Pass |
| VI. Layers | Tooling only; no package changes | Pass |
| VII. Budget | Below | Pass |
| VIII. One source per fact | The question is one script; the floors are read from the manifest, never restated | Pass |
| IX. Tests guard behaviour | The tests assert the commands asked, the exits, the names a line carries | Pass |
| X. What a change makes false | `docs/RELEASING.md` (the two commands, the push, a rerun by hand), the README's release lines; cs-image-system's `REMINDERS.md` "After specification 015" outcome (named, changed there) | Pass |

**Re-check after design**: still passes.

### Budget (Principle VII)

| Measure | Today | Expected | Actual (2026-12-04, T016) | Reason |
| --- | --- | --- | --- | --- |
| Package source lines | unchanged | 0 | 0 | tooling only |
| Tooling (`scripts/`) | 360 | +90 to +130 | +169 (529): `scripts/installable` 156, `scripts/release` +13 net | the question and the wait (`scripts/installable`), the release's two waits. **Over**: the script carries `--floors` (the root manifest's floors read with the standard library, about 20 lines, which the model has no need of), a four-exit command line with its refusals, and a docstring of 28 lines saying the exits; the question itself is the model's, about 45 lines |
| Justfile | 89 lines | +8 to +15 | +31 (120) | `lock`, `published`, the waits before `lock-upgrade` and `init`. **Over**: about 15 of them are recipe lines (`published` is a bash recipe of 11, to say published or tagged-and-pushed); the rest are the comments saying why each recipe waits |
| Test lines | 4,909 | +120 to +200 | +411 (5,320): `tests/tooling/test_installable.py`, 30 tests | the question and the wait under a stand-in. **Over**: the stand-in and six of uv's answers (about 50 lines), and beyond the question and the wait, the five recipes run through `just` with the stand-in (each waits first, and does not go on when the wait says no) and the release's real and dry forms |

*After convergence (T023-T025, 2026-12-04)*: scripts +179 (539;
`scripts/installable` 166, `--locked` +10), Justfile +45 (134: the `wait`
variable, `_locked`, `lock-upgrade`'s second wait, and comments saying
exactly what is waited on), test lines +480 (5,389; the test file 480
lines, 34 tests). Each still over its range, for the reasons above and
`--locked`'s tests.
*After the second convergence (T026, 2026-12-04)*: scripts +195 (555;
`scripts/installable` 182, `--ranges` and the requirements read once for
both it and `--floors`), Justfile +47 (136), test lines +503 (5,412; 35
tests). Still over, for the same reasons.

## Decisions in this plan

- **D1. The question is the plugin's own copy** of cs-image-system's
  (R2), about 60 lines; nothing reads that repository.
- **D2. `just init` waits too.** CI runs `just init`, and so does a local
  checkout; locally the floors are long published, so the wait answers
  at once and costs one interval (30 seconds) for its second answer.
  **Alternative**: a CI-only recipe, keeping local `init` as it is.
  *Amended 2026-12-04 (T023, T028):* `init` waits on the lock's TestPyPI
  versions (`--locked`), what it installs, not the floors; a local run
  still costs one interval: `just init` took 32.0 s, measured.
- **D3. Bounds**: 10 minutes for locks and the install, 60 for
  `just published`, asked every 30 seconds (spec 015's).
- **D4. No release** is named: the plugin's tooling only, nothing
  published changes; the next release uses it (SC-002).
- **D5. Amended 2026-12-04, at convergence (T007, T023).** Every wait
  asks its packages each alone (`--no-deps`): the floors of different
  releases (0.1.13.dev1, 0.1.17.dev1) need not resolve together, and a
  resolver's no from that would be waited on to the bound (T007).
  `just init` waits for what it installs, not the floors: `scripts/installable
  --locked` reads `uv.lock`'s packages whose source is TestPyPI, each as
  `<name>==<locked version>`, never restated, and `init` waits on them
  before `uv sync --locked`; `lock-upgrade` waits on the new lock's
  versions before its sync (T023; FR-001, US2's first scenario). The case
  is the floor move of 2026-12-04 (`93d2888`): the floors at 0.1.13.dev1,
  the lock at 0.1.17.dev1, listed minutes before. *Corrected 2026-12-04, at
  the second convergence (T026):* before its `uv lock --upgrade`,
  `lock-upgrade` waits not on the floors but on the root manifest's ranges
  on the system as written (`--ranges`, for example
  `cs-image-system-system>=0.1.13.dev1,<0.2`, each alone), so uv asks for
  the newest each range allows, and a release TestPyPI lists but does not
  yet serve is waited on. Only a release TestPyPI has not listed at all is
  not waited on: `lock-upgrade` then keeps the older one, as `full-test`'s
  high-end leg reports. `full-test`'s legs resolve afresh without a wait
  (SC-001 is met for the locks and the install, not for those).

## Project Structure

```text
specs/002-installable-rule/
├── spec.md
├── plan.md              # this file
├── research.md          # R1-R5
├── data-model.md
├── contracts/installable.md
├── quickstart.md
├── checklists/requirements.md
└── tasks.md             # /speckit-tasks

scripts/installable                    # new: the question and --wait
scripts/release                        # waits for the floors before its lock; names `just published`
Justfile                               # lock (new), lock-upgrade, init, published (new)
.github/workflows/ci.yml               # unchanged: it runs `just init`
tests/tooling/test_installable.py      # new
docs/RELEASING.md, README.md           # the wait instead of a rerun by hand
```

**Structure Decision**: one script, called by the recipes; no package
changes.

## Delivery order

1. Tests first (the question's form and answers; the wait), seen to fail.
2. `scripts/installable`; the recipes; the release's two places.
3. The documents.
4. `just test`; converge; merge.
5. At the next floor move and the next release, SC-001 and SC-002
   recorded.

## Complexity Tracking

No violation to justify.

## Definition of done

`/speckit-tasks` ends the task list with: the converge run and any task
it appends; the quickstart walked; the squash-merge, the branch kept;
"no release" recorded with its reason (D4), SC-001 and SC-002 recorded
when first met; the status line and the index row say **complete**.
