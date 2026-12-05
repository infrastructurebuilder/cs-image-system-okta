# Feature Specification: The plugin's commands wait until what was just published can be installed

**Feature Directory**: `specs/002-installable-rule`

**Feature Branch**: `feature/002-installable-rule` (from `develop` at `93d2888`)

**Created**: 2026-12-04

**Status**: Drafted, 2026-12-04; planned the same day ([plan.md](plan.md)); tasks ready the same day ([tasks.md](tasks.md), 22 tasks); implemented the same day, `just test` 227 passed; its converge run appended T023-T025, done ([tasks.md](tasks.md), 25 tasks); squash-merged into `develop` (`95b294f`). **Complete, 2026-12-05**, under the constitution's definition of done ([tasks.md](tasks.md)); no release applies

**Input**: User description: "specify the installable rule in the Google Cloud and Okta repositories" (the operator, 2026-12-04, then "B": a specification in each family's own repository). The rule comes from cs-image-system's specification 015 and the operator's reminder of 2026-12-02 in that repository's `REMINDERS.md` ("After specification 015"): apply it wherever a family's code asks TestPyPI for a release just published, its CI, its release recipe and its take of the system, with the same `uv` resolve where cs-image-system's `index-knows` cannot be reached. The Google Cloud family's repository applies the same rule in its specification 001, written the same day. (This takes the number 002; the specification of names on a machine and Okta's ids, which cs-image-system's reminders called "the Okta repository's specification 002", becomes 003.)

**Users served**: the operator who releases the plugin, and who moves its
floor on the system right after the system's release; a plugin author
whose CI runs on those pushes.

## Why

TestPyPI lists a release minutes before every one of its packages can be
installed: its pages are cached, and one cache node answers ahead of
another. cs-image-system met this on its own release walk (its
0.1.15.dev1, 2026-12-02: a take and two CI jobs failed and were rerun by
hand) and cured it in its specification 015: whatever asks TestPyPI for
what a release just published waits until it is **installable**, asked
afresh by `uv` itself, twice in a row, within a bound, saying what it
waited for.

The plugin asks TestPyPI for something just published in four places,
none of which waits:

- **Moving its floors on the system** right after a system release
  (`uv lock`, `just lock-upgrade`): the lock resolves the system's newest
  packages from TestPyPI, and the instance suite's AWS packages with
  them. On 2026-12-04 the plugin moved to the AWS family's renamed
  packages at 0.1.17.dev1 minutes after that release.
- **Its CI on such a commit**: `just init` installs the locked versions
  from TestPyPI.
- **Its release** (`just release`): `uv lock` and `just full-test`, whose
  legs install releases from TestPyPI (the oldest and the newest its
  ranges allow).
- **After its own tag's push**: the plugin's package is uploaded by its
  Publish workflow, and the system's next lock or take of it asks for it
  at once. The plugin's release says it is done when it has tagged,
  before what it published can be installed.

Each of these fails at random when it asks too soon, and the cure today
is to rerun it by hand.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Moving a floor right after a system release needs no rerun (Priority: P1)

The operator moves the plugin's floor on the system to a release the
system has just published, and locks. The lock waits until that release
can be installed from TestPyPI, saying so, and then resolves; it does not
fail because TestPyPI has not caught up.

**Why this priority**: it is the step taken after every system release,
and the one met on 2026-12-04.

**Independent Test**: with a stand-in for the installer that answers "not
yet" and then "yes", the lock recipe waits, says what it waits for, and
locks once the answer is yes twice in a row; at the bound it stops,
saying what was not installable and that nothing changed.

**Acceptance Scenarios**:

1. **Given** a system release listed on TestPyPI but not yet installable,
   **When** the operator locks, **Then** the lock waits, saying which
   package it waits for, and succeeds once it is installable.
2. **Given** the release never becomes installable within the bound,
   **When** the operator locks, **Then** it stops, naming the package and
   the installer's reason, and the lock file is unchanged.
3. **Given** TestPyPI cannot be reached at all, **When** the operator
   locks, **Then** the wait counts it as not yet, and at the bound says
   TestPyPI did not answer.

---

### User Story 2 - CI on a fresh floor does not fail on the race (Priority: P2)

CI on a commit that moved a floor installs the locked versions once they
can be installed, instead of failing when it starts before TestPyPI's
pages are current.

**Why this priority**: a red CI run that a rerun turns green is a step by
hand, and hides real failures.

**Independent Test**: CI's install step, run with a stand-in that answers
"not yet" then "yes", waits and then installs; it fails, naming the
package, only at its bound.

**Acceptance Scenarios**:

1. **Given** a pushed commit whose lock names a release not yet
   installable, **When** CI installs, **Then** it waits within its bound
   and goes on once installable.

---

### User Story 3 - The plugin's release says when what it published can be installed (Priority: P3)

The operator's release recipe, after the tag's push, waits until the
plugin's package at the new version can be installed from TestPyPI, twice
in a row, and only then says the release is published; at its bound it
says what was not yet installable, the release itself done.

**Why this priority**: it is what lets the system's next lock or take
follow at once, with no guess about TestPyPI.

**Independent Test**: the release's wait, under a stand-in, asks for the
package at the version, waits through "not yet", and says published after
two yes answers; at the bound it says the release is tagged and published
but not yet installable.

**Acceptance Scenarios**:

1. **Given** a tag pushed and Publish uploading, **When** the release
   waits, **Then** it says "published and installable" only once the
   package installs, twice in a row.

---

### Edge Cases

- **The read-only `lookup` job** installs the same lock and is covered by
  the same wait; it still never writes to Okta or OPA.
- **The installer's own refusal** (a version that does not exist, a range
  that cannot be met): not a race; reported at once with the installer's
  reason, not waited on. *Amended 2026-12-04, at convergence (T024):* uv
  words "no such version" and "a range no version meets" as it words
  TestPyPI's lag ("No solution found"), so these are waited on to the
  bound and then reported with the installer's reason, as cs-image-system's
  `index-knows` does. Reported at once is only what is not the race: a
  question uv will not parse, and wrong usage.
- **Nothing here retries a push, a tag, an upload or a commit**: only
  installs and resolves are waited on.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Wherever the plugin's commands resolve or install from
  TestPyPI something a release just published (the lock recipes, CI's
  install, the release's lock), they MUST first ask whether it is
  installable, the installer asked afresh with no cached page, and wait
  until it answers yes twice in a row.
- **FR-002**: The question MUST be the same `uv` resolve cs-image-system's
  `index-knows --installable` asks (a dry install of the requirement, no
  cache, the release's index form), made by this repository's own code:
  nothing here reads another repository's checkout.
- **FR-003**: Each wait MUST be bounded, MUST say what it waits for while
  waiting (the package the installer names), and at its bound MUST stop
  naming the package and the installer's reason, or that TestPyPI did not
  answer, having changed nothing.
- **FR-004**: An installer's refusal that is not the race (no such
  version, an unmeetable range) MUST be reported at once, not waited on.
  *Amended 2026-12-04, at convergence (T024):* uv cannot tell "no such
  version" or an unmeetable range from TestPyPI's lag (it says "No solution
  found" for each), so they are waited on to the bound and then reported
  with the installer's reason; what MUST be reported at once, not waited
  on, is a question uv will not parse and wrong usage (exit 3).
- **FR-005**: The release recipe, after the tag's push, MUST wait until
  the plugin's package at the new version is installable, twice in a row,
  before saying the release is published; at its bound it MUST say the
  release is tagged and pushed and that the package is not yet
  installable.
- **FR-006**: Nothing MUST retry a push, a tag, an upload or a commit.
- **FR-007**: The documents that advise a rerun by hand for this race
  (`docs/RELEASING.md`, the README) MUST say the wait does it instead
  (Constitution X).
- **FR-008**: No test, wait or job reaches Okta or OPA (Constitution III);
  the waits ask only TestPyPI, and the tests not even that.

### Key Entities

- **Installable**: a requirement `uv` resolves from TestPyPI asked
  afresh, twice in a row.
- **A wait**: the question asked at an interval within a bound, saying
  what it waits for, ending installable, refused, or at its bound.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The next time the plugin's floor moves right after a system
  release, the lock and the CI run on its commit pass with no rerun.
- **SC-002**: The plugin's next release says "published and installable"
  only after its package installs, and the system's next lock of it needs
  no rerun.
- **SC-003**: Each wait's behaviour (not yet, yes twice, refused, bound,
  TestPyPI silent) is shown by the plugin's acceptance tests under a
  stand-in for the installer, with no call to TestPyPI.

## Assumptions

- The bounds follow cs-image-system's specification 015: asked every
  thirty seconds, sixty minutes for a release's own wait, ten for a lock
  or an install; changed in the plan if the plugin's needs differ.
- `uv` is the installer everywhere the plugin installs, as today.

## Depends on, and waits on it

- Nothing must be done first.
