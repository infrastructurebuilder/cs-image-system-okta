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

---

## Phase 1: Setup

- [ ] T001 Confirm the checkout is on `feature/002-installable-rule` at `49c5e4e` with no change; record the start
- [ ] T002 Run `just test` before any change; record its result (the baseline: 193 passed)

---

## Phase 2: Foundational (the question and the wait)

**Purpose**: `scripts/installable`, which every story calls
(contracts/installable.md).

- [ ] T003 Create `tests/tooling/test_installable.py` (the SPDX header its neighbours carry): under a stand-in `uv`, `scripts/installable 'x==1'` asks `uv pip install --dry-run --refresh --no-cache --color never --target <scratch>` with the release's index form (`--index-url https://test.pypi.org/simple/ --extra-index-url https://pypi.org/simple/ --index-strategy unsafe-first-match`), installs nothing; exits 0 when `uv` resolves, 1 with the resolver's reason on a no or a file not yet served, 2 when the index cannot be reached, 3 when `uv` refuses the question (a requirement it cannot parse); `--wait <minutes>` asks until two yes answers in a row (counted asks), says a new line only when the reason changes, exits 1 at the bound with the last reason (or that TestPyPI did not answer), and exits 3 at once on a refusal, with the interval shortened through an environment variable the script reads. Run it: record that it fails
- [ ] T004 Create `scripts/installable` (Python, no `.py` suffix, executable, the SPDX header, ruff-clean as `scripts/*` are) per contracts/installable.md and research R2-R3: the question, the four exits told apart by uv's own wordings, and `--wait <minutes>`, every 30 seconds by default (`INSTALLABLE_INTERVAL` overrides, a plain number only), two yes answers in a row
- [ ] T005 Checkpoint: T003 passes; `just typecheck` 0 errors; `just lint` clean

---

## Phase 3: User Story 1 - Moving the floor right after a system release needs no rerun (Priority: P1) 🎯 MVP

**Goal**: the locks wait for the root manifest's floors before locking.

**Independent Test**: quickstart step 1; the recipes' waits under the
stand-in.

- [ ] T006 [US1] In `tests/tooling/test_installable.py`: `scripts/installable --floors` reads the root `pyproject.toml`'s requirements on `cs-image-system-*` names and prints each as `<name>==<floor>` (the lower bound), and ignores names without a lower bound; the `just lock` and `just lock-upgrade` recipes run `scripts/installable --wait 10` on those floors before `uv lock` (`--upgrade`), and do not lock when the wait exits non-zero (assert from the recipes' dry form, `just --dry-run`, or a stand-in `uv` that records the order). Run it: record that it fails
- [ ] T007 [US1] In `scripts/installable`: `--floors` (the floors read from the root manifest, never restated); in the `Justfile`: a new `lock` recipe (the floors' wait, then `uv lock`) and `lock-upgrade` waiting the same way first; each recipe's comment says why (a floor names a release published minutes before)
- [ ] T008 [US1] Checkpoint: T006 passes; `just lint`

---

## Phase 4: User Story 2 - CI on a fresh floor does not fail on the race (Priority: P2)

**Goal**: `just init`, which CI runs, waits for the floors before
`uv sync --locked` (plan D2).

**Independent Test**: the `init` recipe's wait under the stand-in.

- [ ] T009 [US2] In `tests/tooling/test_installable.py`: `just init` waits for the floors (bound 10 minutes) before `uv sync --locked --all-extras` and does not sync when the wait exits non-zero. Run it: record that it fails
- [ ] T010 [US2] In the `Justfile`: `init` runs the floors' wait first; its comment says the wait answers at once when the floors are long published (one interval locally, plan D2); `.github/workflows/ci.yml` unchanged (it runs `just init`), its comment on the install step saying so if it describes the install
- [ ] T011 [US2] Checkpoint: T009 passes; `just init` on this machine succeeds (the floors are published); record how long the wait took

---

## Phase 5: User Story 3 - The plugin's release says when what it published can be installed (Priority: P3)

**Goal**: the release's lock waits for the floors; `just published
<version>` waits for the plugin's package after the tag's push.

**Independent Test**: the release's dry form and `just published` under
the stand-in.

- [ ] T012 [P] [US3] In `tests/tooling/test_installable.py` (or `tests/tooling/test_release_refuses_a_held_version.py` beside the release's own tests): `scripts/release`'s real form waits for the floors (10 minutes) before its `uv lock` and stops, nothing bumped or committed, when the wait exits non-zero; its last line names `just published <version>`; `just published 0.2.4` waits (60 minutes) for `cs-image-system-okta-opa-plugin==0.2.4`, saying "published and installable" after two yes answers and, at the bound, that the release is tagged and pushed and that the package is not yet installable. Run it: record that it fails
- [ ] T013 [US3] In `scripts/release`: the floors' wait before its `uv lock` (with the bump undone, as its other refusals do, if it fails after the bump); its closing lines name `just published <version>` after the push. In the `Justfile`: `published version` (the package name from the `packages` variable, `==version`, `--wait 60`)
- [ ] T014 [US3] Checkpoint: T012 passes; `just release 0.2.4 test yes` (the dry form) names the wait and changes nothing

---

## Phase 6: Polish & Cross-Cutting Concerns

- [ ] T015 [P] `docs/RELEASING.md` and `README.md`: the release's two commands become three (`just release`, the push, `just published <version>`); a rerun by hand for TestPyPI's lag is no longer advised where the waits cover it; the new `just lock` named where a floor move is described (FR-007, Constitution X)
- [ ] T016 `just test` to a log: none skipped, the type check 0 errors, the instance suite's golden unchanged; measure the budget and write the plan's "Actual" with a reason for any figure outside its range
- [ ] T017 Walk the quickstart, steps 1 to 3, and record each result (step 2 asks TestPyPI, read-only)
- [ ] T018 Run `/speckit-converge 002`; complete any task it appends, and record what it found
- [ ] T019 Bring the specification's own files up to date: `spec.md`'s status line and its row in `specs/README.md`, with the date
- [ ] T020 **MERGE (the operator's word)**: commit and push the branch; once its CI passes, squash-merge it into `develop` with git-flow (`--squash --keep --push`), the message the outcome, `---`, the plan verbatim; `develop`'s CI passes on the merge
- [ ] T021 Record that no release applies (plan D4: tooling only), and that SC-001 and SC-002 are recorded at the next floor move and the next release; in cs-image-system's `REMINDERS.md`, the "After specification 015" outcome names this specification and the Google Cloud family's 001 (the change made there, with the operator's word)
- [ ] T022 Mark specification 002 **complete** in `spec.md`'s status line and its row in `specs/README.md` once T017 to T021 hold, with the date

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
