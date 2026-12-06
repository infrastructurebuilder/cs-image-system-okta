# Feature Specification: The Okta plugin's repository is named cs-image-system-okta-plugin

**Feature Directory**: `specs/004-rename-repository`

**Feature Branch**: `feature/004-rename-repository` (to be created from `develop` when planning starts)

**Created**: 2026-12-06

**Status**: Drafted, 2026-12-06

**Input**: User description: "rename repo to cs-image-system-okta-plugin" (the operator, 2026-12-06, for this repository). (This takes the number 004: 003 stays reserved for the specification of names on a machine and Okta's ids, which cs-image-system's `REMINDERS.md` names "the Okta repository's specification 003".)

**Users served**: a plugin author who maintains or forks the plugin and
finds it by the name its siblings follow; operators and an adopting team,
who follow the system's documents to the plugin's repository; the
operator who releases the plugin, whose release must keep publishing.

**Advances (GOALS.md)**: none: a repository's name serves no founding
requirement of the system; it makes the Okta plugin's repository named
the way the system's other plugin repositories are, so a reader finds it
where the name says it is.

## Why

The Okta identity plugin lives in `infrastructurebuilder/cs-image-system-okta`.
The repositories of the system's other plugins and families carry the
kind of thing they hold in their names (`cs-image-system-packer-plugin`,
`cs-image-system-azure-plugin`), and the plugin's own distribution is
`cs-image-system-okta-opa-plugin`. A repository named only for the
provider reads as a family or an aggregator, which this one is not: it
holds one plugin. The repository is renamed
`infrastructurebuilder/cs-image-system-okta-plugin`.

A repository's name is written in more places than the repository: in
this repository's own documents, manifests and release workflow; in the
system's documents, starters and tests (cs-image-system-3 names it in
about two dozen files); in the AWS family's carried tests; and in the
index's record of who may publish the plugin's packages, which names the
repository a release must come from. A rename that leaves any of these
behind leaves a wrong statement, a broken link, or a release that can no
longer publish.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The plugin is found by its new name (Priority: P1)

A plugin author, an operator or an adopting team follows a link or a
name from the system's documents, a starter or this repository's own
documents, and arrives at the plugin's repository under its new name.

**Why this priority**: this is the rename.

**Independent Test**: the repository answers at its new address; a
search of the system's repositories finds no statement naming the old
address as the plugin's home.

**Acceptance Scenarios**:

1. **Given** the renamed repository, **When** someone opens
   `github.com/infrastructurebuilder/cs-image-system-okta-plugin`,
   **Then** they reach the plugin's repository with its full history,
   branches, tags and settings.
2. **Given** an old link (`.../cs-image-system-okta`) in a place no one
   could correct (a fork, a bookmark, an old release's metadata), **When**
   it is followed, **Then** it still reaches the repository.
3. **Given** the documents, manifests, starters and tests of this
   repository and of the system's other repositories, **When** they name
   the plugin's repository, **Then** they name it
   `cs-image-system-okta-plugin`.

---

### User Story 2 - A release still publishes (Priority: P2)

The operator who releases the plugin cuts its next release after the
rename, and it publishes as releases did before: from the repository's
own workflow, with no upload token anywhere.

**Why this priority**: a rename that stops publishing would block every
later release of the plugin.

**Independent Test**: the first release after the rename publishes its
packages from the renamed repository's workflow with no token, and they
install.

**Acceptance Scenarios**:

1. **Given** the renamed repository, **When** its next release's tag is
   pushed, **Then** the publish workflow uploads the plugin's packages
   and they install from the index.
2. **Given** the index's record of who may publish the plugin's
   packages, **When** the rename is done, **Then** that record names the
   renamed repository before the next release is tagged.

---

### User Story 3 - Nothing else changes (Priority: P3)

An operator with a configuration that uses the Okta plugin installs it
and runs the system exactly as before the rename.

**Why this priority**: a repository's name is no part of what the plugin
does.

**Independent Test**: the plugin's acceptance tests and the reference
configuration's checks pass as before, with the same distribution,
import and entry-point names.

**Acceptance Scenarios**:

1. **Given** the rename, **When** the plugin is installed by its
   distribution name, **Then** it installs, loads and behaves as before.
2. **Given** this repository's CI, **When** it runs after the rename,
   **Then** it passes.

### Edge Cases

- A statement that records history (a past incident, a change log entry,
  a completed specification's records) names the repository as it was
  then: it keeps its words, and only a link that would otherwise break is
  pointed at the new address.
- A local checkout of the repository keeps working after the rename (its
  `origin` may name the old address, which redirects); the operator's own
  checkouts and the editor workspace that lists them are the operator's.
- The rename must not collide with an existing repository of that name
  (none exists on 2026-12-06).
- Another repository's CI or release reads the plugin from the index by
  its distribution name, not by the repository: it is unaffected.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The repository MUST be named
  `infrastructurebuilder/cs-image-system-okta-plugin`, with its history,
  branches, tags, issues, settings and secrets kept.
- **FR-002**: The old address MUST keep reaching the repository.
- **FR-003**: Every statement in this repository that names the
  repository (its README, documents, package manifests' links, release
  workflow, constitution) MUST name the new one, except statements that
  record history (Edge Cases).
- **FR-004**: Every statement in the system's other repositories
  (cs-image-system-3's documents, starters, tests and reminders; the AWS
  family's tests; the reference configuration and the starters, where
  they name it) that names the plugin's repository MUST name the new
  one, except statements that record history; each repository's change
  goes through that repository's own branch and merge.
- **FR-005**: The index's record of who may publish the plugin's packages
  MUST name the renamed repository before the plugin's next release is
  tagged, and that release MUST publish with no upload token.
- **FR-006**: The plugin's distribution name, import package, entry
  points and namespace MUST NOT change.
- **FR-007**: Each changed repository's acceptance tests MUST pass after
  its change.

### Key Entities

- **The plugin's repository**: its address, the place its releases come
  from, the home the system's documents point to.
- **A statement naming it**: a link, a name in prose, a manifest's URL, a
  test's expectation, a release record.
- **The publishing record**: the index's list of repositories and
  workflows allowed to publish the plugin's packages.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The repository answers at its new address, and the old
  address reaches it too.
- **SC-002**: A search of the system's repositories finds zero statements
  naming the old address as the plugin's current home (history records
  excepted).
- **SC-003**: The plugin's first release after the rename publishes all
  of its packages with no token, and they install.
- **SC-004**: The acceptance tests of every repository the rename
  changed pass, and the plugin's distribution and import names are the
  same before and after.

## Assumptions

- "Rename repo" means the GitHub repository; the distribution
  `cs-image-system-okta-opa-plugin` and every name inside the plugin stay
  as they are.
- The operator renames the repository on GitHub and updates the index's
  publishing record (both are the operator's actions on accounts this
  work does not act on); the work here prepares and corrects everything
  else, and says when each of the operator's steps is due.
- The local checkout's folder name (`cs-image-system-okta`) and the
  editor workspace are the operator's to rename; documents here name the
  repository, not anyone's folder.
- GitHub's redirect from the old name holds while no new repository takes
  the old name.
- The repository's GitHub default branch (`main`) and its other settings
  are unchanged by this specification.
