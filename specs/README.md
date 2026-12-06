# Specifications

Work on the Okta plugin is specified here with Spec Kit, under the
[constitution](../.specify/memory/constitution.md). A specification says
what changes and why, for a named user, and ends in an acceptance that a
command or a CI job can pass or fail. The plugin as it arrived from
cs-image-system-3 (specification 008 there) is not specified here; its
golden and its tests describe it.

Each specification is one directory: `spec.md` says what and why,
`plan.md` how, and `tasks.md` the steps, each ticked when it is done and
recorded with its evidence. A specification is **complete** only when
the constitution's definition of done holds (Development Workflow: every
task checked and recorded, `/speckit-converge` run after the last
implementation, its quickstart walked, its branch squash-merged, its
release published with every run it started green when its plan names
one, and its status line saying so); until then a merged one is
**merged**.

**Converged** is ✅ when the last `/speckit-converge` run on the
specification appended no task, and ❌ when it appended tasks or has
never been run. **Last converge check** is the date of that run, or
`never`. A ❌ whose appended tasks are all done still meets the
definition of done; the mark says only what the last run found.

| # | Spec | Converged | Serves | Ends in | State | Needs first | Branch | Tasks | Released in | Last converge check |
| ---: | --- | --- | --- | --- | --- | --- | --- | ---: | --- | --- |
| 1 | [001 A release is published with no token anywhere](001-trusted-publishing/spec.md) | ✅ | operators; a plugin author, and whoever forks the repository | a pushed release tag publishing the plugin to TestPyPI, then PyPI, with no upload token stored or exported | complete 2026-11-22: 0.2.0 published by it to TestPyPI and PyPI; its first converge run appended T013-T014, done; a second run appended nothing: converged ([tasks](001-trusted-publishing/tasks.md)) | nothing | `feature/008-trusted-publishing` (named under cs-image-system-3's spec 008, kept) | 14 | 0.2.0 | 2026-11-22 |
| 2 | [002 The plugin's commands wait until what was just published can be installed](002-installable-rule/spec.md) | ❌ | the operator who releases; a plugin author whose CI runs on those pushes | the plugin's next floor move and release passing with no rerun, the release saying published only once its package installs | complete 2026-12-05: merged (`95b294f`, and T029 `96435c8`); two converge runs (2026-12-04) appended T023-T025 and T026-T028, all done; no release applies ([tasks](002-installable-rule/tasks.md), 29 of 29) | nothing | `feature/002-installable-rule` | 29 | none | 2026-12-04 |
| 3 | [004 The Okta plugin's repository is named cs-image-system-okta-plugin](004-rename-repository/spec.md) | ❌ | a plugin author; operators and an adopting team; the operator who releases | the repository answering at its new address, no statement left naming the old one, and its next release publishing with no token | drafted, 2026-12-06 ([spec](004-rename-repository/spec.md)) | nothing | `feature/004-rename-repository` (not yet) | | | never |

## The order, and what stands beside the specifications

The rows are in the order the specifications were built, or are to be.
The number 003 is reserved for the specification of names on a machine
and Okta's ids, which cs-image-system-3's `REMINDERS.md` names "the Okta
repository's specification 003"; it is written when the operator raises
it. A specification to take the plugin past read-only waits in the same
reminders.

The plugin is one of the system's plugins released from a repository of
its own, beside the Google Cloud and AWS families; the system itself is
[cs-image-system-3](https://github.com/infrastructurebuilder/cs-image-system-3),
whose specifications 008 (the plugin's move here), 013 (TestPyPI until
1.0) and 016 (consistent package names) changed this repository too.

## Working on a specification

`/speckit-clarify` to settle open points, `/speckit-plan`,
`/speckit-tasks`, `/speckit-implement`, then `/speckit-converge`. One
feature branch per specification, `feature/<name>` from `develop`.
