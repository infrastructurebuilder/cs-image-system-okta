# Tasks: The plugin's commands wait until what was just published can be installed

**Input**: [spec.md](spec.md), [plan.md](plan.md),
[research.md](research.md), [data-model.md](data-model.md),
[contracts/installable.md](contracts/installable.md),
[quickstart.md](quickstart.md)

**Tests**: requested (SC-003: each wait's behaviour shown under a
stand-in for the installer). Written first and seen to fail
(Constitution II and IX).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel (different files, nothing unfinished it
  depends on)
- **[Story]**: the user story it serves (US1 to US3)
- Every path is relative to the repository root.

## Working rules

- The work is on `feature/002-installable-rule`, from `develop` at
  `93d2888` (spec `d9829c6`, plan `49c5e4e`).
- Nothing is committed, pushed, merged, released or published unless
  the operator asks.
- Tests never reach TestPyPI: `uv` is a stand-in on the `PATH` that
  records its arguments and answers as told (the pattern of
  cs-image-system's `tests/test_index_knows.py`). Only quickstart step 2
  asks TestPyPI, read-only, by hand.
- No test asserts a sentence (Constitution IX): assert the command asked,
  the exits, and the names a line carries.
- Nothing reaches Okta or OPA (Constitution III, FR-008): the waits ask
  only TestPyPI, and the tests not even that.
- Nothing retries a push, a tag, an upload or a commit (FR-006).
- Run every `just` and `uv` command with cs-image-system's virtual
  environment off the `PATH`.

## Records

Filled in as tasks complete.

| Task | Record |
| --- | --- |
| T001 | 2026-12-04, 15:36 CST: on `feature/002-installable-rule` at `da472ca` ("tasks ready", the commit after the plan's `49c5e4e` the task names), no change in the tree. |
| T002 | 2026-12-04: `just test` before any change: ruff clean, REUSE compliant, pyright `0 errors, 0 warnings, 0 informations`, the surface check kept, **193 passed** in 70 s (1 min 23 s in all). |
| T003 | 2026-12-04: `tests/tooling/test_installable.py`, 17 tests (the question's form, its four answers, the wait's two yes in a row, its reason lines, its bound, silence counted as not yet, its refusal at once, `INSTALLABLE_INTERVAL` a plain number only), under a stand-in `uv` that records its arguments and answers each dry install in turn. Run before the script existed: **17 failed**. |
| T004 | 2026-12-04: `scripts/installable` (156 lines, executable, the SPDX header, standard library only, since `just init` runs it before anything is installed): the question as cs-image-system's `index-knows --installable` asks it (its index form and uv's wordings copied, nothing read from that repository), exits 0/1/2/3, and `--wait <minutes>`. `--floors` was written here too, ahead of its tests (T006). T003: **17 passed**. |
| T005 | 2026-12-04: T003 17 passed; `just typecheck` 0 errors; `just lint` clean (after dropping an unused import). |
| T006 | 2026-12-04: six tests: the floors read from a manifest written for the test (lower bounds `>=`, `==`, `~=`; a name with no lower bound, a third-party name and an `include-group` entry ignored), the root manifest's floors printed with nothing asked, and `just lock`/`just lock-upgrade` run for real under the stand-in. **Not `just --dry-run`**: the simplest faithful test is the recipes themselves under the stand-in, whose log shows the order (the asks before `lock`) and that nothing locks when the wait says no. First run: the 2 floors tests passed (`--floors` already written in T004, out of the tests-first order), **the 4 recipe tests failed**. |
| T007 | 2026-12-04: the `Justfile`: `lock` (new) and `lock-upgrade` (which keeps its sync after the lock) depend on a private `_floors` recipe, `scripts/installable --wait 10 --floors`; each comment says why. **Decided differently from the plan**: the floors are asked each alone (`--no-deps`): the floors of different releases (`0.1.13.dev1`, `0.1.17.dev1`) need not resolve together, and a resolver's no would be waited on for ten minutes and fail every `init`. T006: 23 passed. |
| T008 | 2026-12-04: 23 passed; `just lint` clean. |
| T009 | 2026-12-04: two tests: `just init` asks the floors twice, then `uv sync --locked --all-extras`; when the wait says no, nothing is synced. **2 failed**. |
| T010 | 2026-12-04: `init` depends on `_floors`; its comment says a floor long published costs one interval (D2). `.github/workflows/ci.yml` unchanged: its install step runs `just init` and has no comment describing the install. 25 passed. |
| T011 | 2026-12-04: `just init` on this machine: exit 0 in **32.1 s** (two asks of about a second each, and the 30-second interval); the eleven floors installable twice in a row; `uv sync` checked 81 packages; nothing in the tree changed. |
| T012 | 2026-12-04: five tests: the release's real form waits (`--wait 10 --floors`) before its `uv lock`, its last line names `just published 0.2.4`; a wait that says no stops it with nothing bumped, locked, tested, committed or tagged; its dry form names the wait and asks nothing; `just published 0.2.4` asks for `cs-image-system-okta-opa-plugin==0.2.4` (with its dependencies) with a 60-minute bound until two yes answers; at its bound its last line names `v0.2.4` and the package. A sixty-minute bound cannot be run in a test, so `published` takes the bound as an optional second argument (default 60), and the test passes 0. **5 failed**. |
| T013 | 2026-12-04: `scripts/release` waits for the floors **before the bump** (still before its `uv lock`): the floors do not depend on the bump, so a failed wait has nothing to undo and says "nothing was changed"; its dry line names the wait and `just published <version>`; both closing lines name `just published <version>`. The `Justfile`: `published version minutes="60"` (the package from `packages`). `just pytest tests/tooling`: 40 passed; lint clean. |
| T014 | 2026-12-04: `just release 0.2.4 test yes`: `init`'s wait passed; the dry line names `scripts/installable --wait 10 --floors` and `just published 0.2.4`; `pyproject.toml`, the plugin's manifest and `uv.lock` unchanged (their checksums), no tag `v0.2.4`. It read both indexes' JSON, read-only, as its probes always do. |
| T015 | 2026-12-04: `docs/RELEASING.md`: three commands (`just release`, the push, `just published <version>`); a paragraph saying TestPyPI's lag is waited on, where, at what bound, and that a push, tag or upload is never retried; the fork's release step names `just published`. `README.md`: `just lock` and the floors' wait under building and testing; `just published` under releasing. No document advised a rerun by hand before. |
| T016 | 2026-12-04: `just test`: ruff clean, REUSE compliant, pyright `0 errors, 0 warnings, 0 informations`, the surface check kept, **223 passed** in 79.75 s (193 + 30), none skipped; the golden unchanged (no file under `tests/instance/golden` touched). The budget's Actual in [plan.md](plan.md): scripts +169, Justfile +31, test lines +411, all over their ranges, each with its reason. |
| T017 | 2026-12-04: quickstart. Step 1: `just pytest tests/tooling/test_installable.py`: 30 passed, no call to TestPyPI. Step 2, read-only against TestPyPI: `cs-image-system-okta-opa-plugin==0.2.1`: `exit 0`; `==0.0.0`: `exit 1`, `installable: not yet: Because there is no version of cs-image-system-okta-opa-plugin==0.0.0 ...`. Step 3: `just test`: 223 passed, none skipped. |
| T018 | 2026-12-04, `/speckit-converge 002` by an independent read-only assessor, each finding put to a refuter, `tasks.md`'s checksum recorded first and unchanged before the append: five findings; three held: `init` waited only for the floors while the lock named newer versions (the `93d2888` case; HIGH), FR-004's refusal-at-once unmet and unamended, the documents claiming more than the waits did; two refuted (full-test's legs are outside FR-001's places; `just published` as its own command is the plan's decision). Appended T023-T025 (Phase 7), done (above) |
| T019 | 2026-12-04: `spec.md`'s status line and the row in `specs/README.md` say implemented, 25 tasks, the converge run's three tasks done |
| T023 | 2026-12-04: `scripts/installable --locked` (`uv.lock`'s packages whose source is TestPyPI, each `<name>==<locked version>`, read from the lock, asked alone with `--no-deps`); the `Justfile`: a `wait` variable, `_locked`, `init: _locked` (the lock's versions instead of the floors: what `init` installs), `lock-upgrade` waits on the floors, locks, waits on the new lock's versions, then syncs (its sync kept). Tests first: the lock's versions read from a lock written for the case of `93d2888` (floors at 0.1.13.dev1, the lock at 0.1.17.dev1, disjoint from the floors), the repository's lock printed with nothing asked, `init` asking the lock's versions before its sync, `lock-upgrade`'s order (floors, `lock --upgrade`, the lock's versions, `sync`) and no sync when the second wait says no: **5 failed**, then 44 passed in `tests/tooling`. Real `just init`: exit 0 in 32.0 s, the 15 TestPyPI versions installable twice in a row, `uv.lock` unchanged. The plan's D5 records this and T007's `--no-deps`. **Reading chosen**: `init` waits on the lock only, not the floors as well: the lock's versions are what it installs, and two waits would cost a second interval on every CI run; say "init waits on the floors too" to add them back. |
| T024 | 2026-12-04: dated amendments: `spec.md` FR-004 and its edge case, research R2, `contracts/installable.md`'s exit-3 row (and the contract's `--floors`/`--locked` section and `init`/`lock-upgrade` rows, for T006 and T023). No code change: the script already answers 1 to "No solution found" whatever its cause, and 3 only to a question uv will not parse or wrong usage; `test_the_wait_stops_at_its_bound_with_the_last_reason` waits on "no version of cs-image-system-contract==0.5.9" to its bound, exit 1, naming it. |
| T025 | 2026-12-04: `docs/RELEASING.md`: the three things waited on (the floors, the lock's TestPyPI versions, `just published`) with where and their bounds; a version that does not exist is waited on to the bound; `lock-upgrade` may keep an older release TestPyPI has not listed; `full-test`'s legs resolve afresh without a wait. `README.md`: the same, briefly. The `Justfile`: `init`, `lock-upgrade`, `_locked`, `full-test` (its legs do not wait) and `release` (it waits for the floors; `just published` after the push). `just test`: **227 passed** in 115.26 s, none skipped, pyright 0 errors, lint and REUSE clean. |
| T026 | 2026-12-04: `scripts/installable --ranges`: the root manifest's requirements on the system as written (extras and markers aside, for example `cs-image-system-system>=0.1.13.dev1,<0.2`; 11 today), read once with `--floors` from one reader, never restated; asked each alone (`--no-deps`). `lock-upgrade` now waits on `--ranges` (10 minutes) before `uv lock --upgrade`, **in place of the floors** (the floors are below the newest a range allows, so they added a wait and nothing an upgrade needs), then on `--locked` before its sync. Tests first: the ranges read from the test manifest, the repository's ranges printed with nothing asked, `lock-upgrade`'s asks before its lock carrying the ranges with `--no-deps`: **3 failed**, then 45 passed in `tests/tooling`; lint clean. Corrected: plan D5 (and Summary), `docs/RELEASING.md` (a fourth wait, the ranges; only a release not listed at all is not waited on), `README.md`, the `lock-upgrade` comment in the `Justfile`. |
| T027 | 2026-12-04: `contracts/installable.md`'s `just release` row: the floors (`--floors`, 10 minutes) before its bump and its `uv lock`; the lock's versions only through its `init` prerequisite. Also its `lock-upgrade` row (`--ranges`) and its `--ranges` paragraph. |
| T028 | 2026-12-04: dated notes: plan Summary (what each recipe waits on) and D2 (`init` waits on `--locked`; `just init` 32.0 s measured); research R4 (the same, with `--ranges`); `data-model.md` "A requirement asked" (the lock's `<name>==<locked version>` and the ranges as written). `just test`: **228 passed** in 98.25 s, none skipped, pyright 0 errors, lint and REUSE clean. |
| T029 | 2026-12-04, on `feature/002-lock-upgrade-message` from `develop` at `95b294f`: `scripts/installable --wait <minutes> --wrote <file>`: never passed to uv; at the bound the last line names the file as already rewritten instead of "nothing changed"; `--wrote` with no file, no requirement or no `--wait` exits 3 and asks nothing. The `Justfile`: `lock-upgrade`'s wait after `uv lock --upgrade` is `{{wait}} --wrote uv.lock --locked` (its comment says so, and that `git checkout -- uv.lock` puts it back); `init`'s wait passes no file. Tests first, 7 new: the bound line names `uv.lock` and uv's arguments carry neither `--wrote` nor the file; four refused forms; `lock-upgrade` and `init` run to their bound through `just --set wait "... --wait 0.02"` (the recipe lines unchanged, the bound shortened): `lock-upgrade` has locked, has not synced, and its last line names `uv.lock`; `init`'s does not. First run: **2 failed** (the bound line, `lock-upgrade`); the 4 refused forms and `init`'s already held, since the script refused any `--` argument among the requirements. Then 52 passed in `tests/tooling`, lint clean. The contract's `--wait` section and `lock-upgrade` row amended, dated. `just test`: **235 passed** in 96.06 s, none skipped, pyright 0 errors, lint and REUSE clean. |
| T020 | 2026-12-05, the operator's words ("commit and push both", then "merge both installable specs", then "commit, push and merge both fixes"): the branch committed and pushed (`4f5146e`, then `8051b0e` for the second converge run's tasks), its CI passing; squash-merged into `develop` as `95b294f` with git-flow (`--squash --keep --push`), the message the outcome, `---`, the plan verbatim; `git diff develop` and the branch empty; the branch kept on origin; `develop`'s CI passed on the merge; T029, found afterwards, merged as `96435c8` from `feature/002-lock-upgrade-message`, its CI and `develop`'s passing |
| T021 | 2026-12-05: no release applies (plan D4: tooling only; nothing published changes); SC-001 and SC-002 are recorded at the next floor move and the next release. cs-image-system's `REMINDERS.md` "After specification 015" records the outcome (the Google Cloud family's 001 and the Okta plugin's 002), on a records branch there |
| T022 | 2026-12-05: every task done and recorded; two converge runs, every task they appended done; the quickstart walked (T017); squash-merged; no release (T021); `spec.md`'s status line and the index row say **complete**, 2026-12-05 |

---

## Phase 1: Setup

- [X] T001 Confirm the checkout is on `feature/002-installable-rule` at `49c5e4e` with no change; record the start
- [X] T002 Run `just test` before any change; record its result (the baseline: 193 passed)

---

## Phase 2: Foundational (the question and the wait)

**Purpose**: `scripts/installable`, which every story calls
(contracts/installable.md).

- [X] T003 Create `tests/tooling/test_installable.py` (the SPDX header its neighbours carry): under a stand-in `uv`, `scripts/installable 'x==1'` asks `uv pip install --dry-run --refresh --no-cache --color never --target <scratch>` with the release's index form (`--index-url https://test.pypi.org/simple/ --extra-index-url https://pypi.org/simple/ --index-strategy unsafe-first-match`), installs nothing; exits 0 when `uv` resolves, 1 with the resolver's reason on a no or a file not yet served, 2 when the index cannot be reached, 3 when `uv` refuses the question (a requirement it cannot parse); `--wait <minutes>` asks until two yes answers in a row (counted asks), says a new line only when the reason changes, exits 1 at the bound with the last reason (or that TestPyPI did not answer), and exits 3 at once on a refusal, with the interval shortened through an environment variable the script reads. Run it: record that it fails
- [X] T004 Create `scripts/installable` (Python, no `.py` suffix, executable, the SPDX header, ruff-clean as `scripts/*` are) per contracts/installable.md and research R2-R3: the question, the four exits told apart by uv's own wordings, and `--wait <minutes>`, every 30 seconds by default (`INSTALLABLE_INTERVAL` overrides, a plain number only), two yes answers in a row
- [X] T005 Checkpoint: T003 passes; `just typecheck` 0 errors; `just lint` clean

---

## Phase 3: User Story 1 - Moving the floor right after a system release needs no rerun (Priority: P1) 🎯 MVP

**Goal**: the locks wait for the root manifest's floors before locking.

**Independent Test**: quickstart step 1; the recipes' waits under the
stand-in.

- [X] T006 [US1] In `tests/tooling/test_installable.py`: `scripts/installable --floors` reads the root `pyproject.toml`'s requirements on `cs-image-system-*` names and prints each as `<name>==<floor>` (the lower bound), and ignores names without a lower bound; the `just lock` and `just lock-upgrade` recipes run `scripts/installable --wait 10` on those floors before `uv lock` (`--upgrade`), and do not lock when the wait exits non-zero (assert from the recipes' dry form, `just --dry-run`, or a stand-in `uv` that records the order). Run it: record that it fails
- [X] T007 [US1] In `scripts/installable`: `--floors` (the floors read from the root manifest, never restated); in the `Justfile`: a new `lock` recipe (the floors' wait, then `uv lock`) and `lock-upgrade` waiting the same way first; each recipe's comment says why (a floor names a release published minutes before)
- [X] T008 [US1] Checkpoint: T006 passes; `just lint`

---

## Phase 4: User Story 2 - CI on a fresh floor does not fail on the race (Priority: P2)

**Goal**: `just init`, which CI runs, waits for the floors before
`uv sync --locked` (plan D2).

**Independent Test**: the `init` recipe's wait under the stand-in.

- [X] T009 [US2] In `tests/tooling/test_installable.py`: `just init` waits for the floors (bound 10 minutes) before `uv sync --locked --all-extras` and does not sync when the wait exits non-zero. Run it: record that it fails
- [X] T010 [US2] In the `Justfile`: `init` runs the floors' wait first; its comment says the wait answers at once when the floors are long published (one interval locally, plan D2); `.github/workflows/ci.yml` unchanged (it runs `just init`), its comment on the install step saying so if it describes the install
- [X] T011 [US2] Checkpoint: T009 passes; `just init` on this machine succeeds (the floors are published); record how long the wait took

---

## Phase 5: User Story 3 - The plugin's release says when what it published can be installed (Priority: P3)

**Goal**: the release's lock waits for the floors; `just published
<version>` waits for the plugin's package after the tag's push.

**Independent Test**: the release's dry form and `just published` under
the stand-in.

- [X] T012 [P] [US3] In `tests/tooling/test_installable.py` (or `tests/tooling/test_release_refuses_a_held_version.py` beside the release's own tests): `scripts/release`'s real form waits for the floors (10 minutes) before its `uv lock` and stops, nothing bumped or committed, when the wait exits non-zero; its last line names `just published <version>`; `just published 0.2.4` waits (60 minutes) for `cs-image-system-okta-opa-plugin==0.2.4`, saying "published and installable" after two yes answers and, at the bound, that the release is tagged and pushed and that the package is not yet installable. Run it: record that it fails
- [X] T013 [US3] In `scripts/release`: the floors' wait before its `uv lock` (with the bump undone, as its other refusals do, if it fails after the bump); its closing lines name `just published <version>` after the push. In the `Justfile`: `published version` (the package name from the `packages` variable, `==version`, `--wait 60`)
- [X] T014 [US3] Checkpoint: T012 passes; `just release 0.2.4 test yes` (the dry form) names the wait and changes nothing

---

## Phase 6: Polish & Cross-Cutting Concerns

- [X] T015 [P] `docs/RELEASING.md` and `README.md`: the release's two commands become three (`just release`, the push, `just published <version>`); a rerun by hand for TestPyPI's lag is no longer advised where the waits cover it; the new `just lock` named where a floor move is described (FR-007, Constitution X)
- [X] T016 `just test` to a log: none skipped, the type check 0 errors, the instance suite's golden unchanged; measure the budget and write the plan's "Actual" with a reason for any figure outside its range
- [X] T017 Walk the quickstart, steps 1 to 3, and record each result (step 2 asks TestPyPI, read-only)
- [X] T018 Run `/speckit-converge 002`; complete any task it appends, and record what it found
- [X] T019 Bring the specification's own files up to date: `spec.md`'s status line and its row in `specs/README.md`, with the date
- [X] T020 **MERGE (the operator's word)**: commit and push the branch; once its CI passes, squash-merge it into `develop` with git-flow (`--squash --keep --push`), the message the outcome, `---`, the plan verbatim; `develop`'s CI passes on the merge
- [X] T021 Record that no release applies (plan D4: tooling only), and that SC-001 and SC-002 are recorded at the next floor move and the next release; in cs-image-system's `REMINDERS.md`, the "After specification 015" outcome names this specification and the Google Cloud family's 001 (the change made there, with the operator's word)
- [X] T022 Mark specification 002 **complete** in `spec.md`'s status line and its row in `specs/README.md` once T017 to T021 hold, with the date

---

## Dependencies & Execution Order

- **Phase 1**, then **Phase 2** (the script) blocks every story.
- **US1** (T006-T008), **US2** (T009-T011) and **US3** (T012-T014) each
  need Phase 2; US2 reuses US1's `--floors`; US3 is independent of both
  but shares `tests/tooling/test_installable.py` (edit in turn).
- **Phase 6** after the stories; T020 the operator's word.

## Parallel Opportunities

- T012 beside US1 when written in the release's own test file.
- T015 beside T016's preparation.

## Implementation Strategy

- **MVP**: Phases 1 to 3: the question, the wait, and the locks.
- Then CI's install, the release's waits, the documents, the proof,
  convergence and the merge.

---

## Phase 7: Convergence

- [X] T023 Make `just init` (which CI's verify and lookup jobs run) and `just lock-upgrade` wait for what the lock names, not only the floors: `scripts/installable --locked` reads `uv.lock`'s packages whose source is the TestPyPI index and asks each as `<name>==<locked version>` (alone, with `--no-deps`, read from the lock and never restated); `init` waits on them (10 minutes) before `uv sync --locked`; `lock-upgrade` waits on them after its `uv lock --upgrade` and before its sync; tests under the stand-in with a lock naming versions above the floors (the 2026-12-04 floor move, `93d2888`, is the case: floors at 0.1.13.dev1, the lock at 0.1.17.dev1); record in plan.md, with a date, this and T007's `--no-deps` choice per FR-001, US2/AC1, SC-001 (partial)
- [X] T024 Amend FR-004 and its edge case (`spec.md`), research R2 and `contracts/installable.md`'s exit-3 row with a dated note: uv words "no such version" and "a range no version meets" as it words TestPyPI's lag ("No solution found"), so these are waited on to the bound and then reported with the installer's reason, as cs-image-system's `index-knows` does; exit 3 is a question uv will not parse, and wrong usage per FR-004 (contradicts)
- [X] T025 Make `docs/RELEASING.md` (~21-31), `README.md` and the `Justfile`'s comments say exactly what is waited on (the floors, the lock's TestPyPI-sourced versions after T023, and `just published`), and that `lock-upgrade` may still keep an older release when TestPyPI has not yet listed the newest, and that full-test's legs resolve afresh without a wait (the plan's scope, FR-001's places) per FR-007, Constitution X (partial)

---

## Phase 8: Convergence

- [X] T026 Before `just lock-upgrade`'s `uv lock --upgrade`, wait (10 minutes, each asked alone with `--no-deps`) on the root manifest's system ranges as written (for example `cs-image-system-system>=0.1.13.dev1,<0.2`), so uv asks for the newest version each range allows and a listed-but-not-yet-served release is waited on; a stand-in test; correct plan D5, `docs/RELEASING.md`, `README.md` and the `Justfile` comment, which said only a not-yet-listed release is not waited on per FR-001 ("the lock recipes"), research R1, FR-007 (partial)
- [X] T027 Correct `contracts/installable.md`'s `just release` row: it waits for the root manifest's floors (`--floors`, 10 minutes) before its bump and its `uv lock` (the lock's versions only through its `init` prerequisite), not "the same" as `init` per Constitution X (contradicts)
- [X] T028 Bring the plan's Summary and D2, research R4 and `data-model.md` ("A requirement asked") to T023: `just init` waits on the lock's TestPyPI versions (`--locked`), a local run costing one interval (32.0 s measured), with dated notes; `data-model.md` adds the lock's `<name>==<locked version>` per Constitution X (contradicts)

---

## Phase 9: Follow-up after the merge

- [X] T029 (added by the lead, 2026-12-04, the operator's word "fix the Okta lock-upgrade message"; found by the Google Cloud family's second converge run in the same design there, its T026) When `just lock-upgrade`'s wait after its `uv lock --upgrade` reaches its bound, its last line says `uv.lock` has already been rewritten, not that nothing was changed: `scripts/installable --wait <minutes> --wrote <file>` for a caller that has already changed something (as the Google Cloud family's), with a test under the stand-in that the line names the lock as written and `init`'s does not; the contract's `--wait` section and `lock-upgrade` row say so, dated per FR-003, contracts/installable.md (contradicts)
