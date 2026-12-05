# SPDX-FileCopyrightText: 2026 Mykel Alvis <mykelalvis@infrastructurebuilder.org>
#
# SPDX-License-Identifier: Apache-2.0

# The Okta identity plugin's lifecycle: init, build, test, full-test, release.
# Everything of the system it needs comes from the package index by range
# (pyproject.toml); nothing here reads another repository's checkout.

set shell := ["bash", "-uc"]

packages := "okta-opa-plugin"
# the installable wait of the locks and the install: ten minutes at most (scripts/installable)
wait := "uv run --no-sync python scripts/installable --wait 10"

default:
	@just --list

# One-time setup, idempotent: the environment exactly as the lock has it, from the index.
# CI runs it on the commit that moved a floor or the lock, pushed minutes after the release
# it names, so it waits first until every version the lock takes from TestPyPI can be
# installed; when they are long published, as on a local checkout, the wait answers yes at
# once and costs one interval (30 seconds)
init: _locked
	uv sync --locked --all-extras

# The lock after a floor moves in pyproject.toml (the system's packages, the AWS family's):
# a floor names a release published minutes before, and TestPyPI lists a release before
# it serves it, so the lock waits first until the floors can be installed
lock: _floors
	uv lock

# Move the lock, on purpose, to the newest releases the ranges allow (the SDK, the
# system's `.dev` line, every third-party name) and sync to it. `just test` is only
# as new as the lock; `full-test`'s high-end leg says when the lock is behind. Run it
# then, or at each release of the SDK or the system, then `just test`; if the golden
# moves, `just golden-regen` and read every rewritten file. It waits first until the
# newest release each of the root manifest's ranges on the system allows can be installed
# (a release listed but not yet served is waited on), and again, before it syncs, until
# the versions the new lock takes from TestPyPI can be (at that bound it says uv.lock
# was already rewritten: `git checkout -- uv.lock` puts it back). A release TestPyPI
# has not listed at all is not waited on: the lock then keeps the older one, which
# `full-test`'s high-end leg reports
lock-upgrade:
	{{wait}} --ranges
	uv lock --upgrade
	{{wait}} --wrote uv.lock --locked
	uv sync --locked --all-extras

# Wait, ten minutes at most, until the root manifest's floors on the system install from
# TestPyPI, each asked alone, twice in a row (scripts/installable); it changes nothing
_floors:
	{{wait}} --floors

# The same wait for every version uv.lock takes from TestPyPI, each asked alone
_locked:
	{{wait}} --locked

# The plugin's wheel and sdist, in dist/
build:
	uv build --all-packages

# The local acceptance tests: lint, the type check (zero errors), the plugin's
# surface self-check, and every unit and instance test with the golden, under the
# test kit's strict session (a run that collects nothing or skips anything fails)
test: lint typecheck surface-check pytest

# `test`, then the legs that need more than the process: the low end of the SDK
# ranges; the high end, resolved afresh in a scratch copy (never writing uv.lock),
# each from the index with no installable wait (a release minutes old may need a rerun);
# and the `standard-aws` starter rendered, validated and dry-run with the system and
# the AWS family from the index (scripts/full-test-legs says each leg)
full-test: test
	uv run --no-sync python scripts/full-test-legs

# Cut a release of the plugin: PART is a bump-my-version part (major, minor,
# patch) or an explicit version; INDEX is `test` (TestPyPI; `pypi` is refused until 1.0), the index an
# upload token in the environment uploads to (none needed: see below). It refuses a
# version either index ever held, waits (ten minutes at most) until the floors can be
# installed, moves the plugin's number, locks, runs `full-test` (whose legs do not wait),
# builds, then commits and tags v<version>. Pushing the tag publishes it (the Publish
# workflow, by trusted publishing: docs/RELEASING.md); `just published <version>` then
# waits until it can be installed. `yes` as the third argument is the dry form: the
# plan, nothing changed.
release part index="test" dry="no": init
	uv run --no-sync python scripts/release "{{part}}" "{{index}}" "{{dry}}"

# After the release's tag is pushed: wait (MINUTES, sixty by default) until the plugin's
# package at VERSION installs from TestPyPI, twice in a row, so that the system's next lock
# or take of it needs no rerun. It changes nothing; at its bound the release stays tagged
# and pushed, and it says which package is not yet installable
published version minutes="60":
	#!/usr/bin/env bash
	set -uo pipefail
	req="cs-image-system-{{packages}}=={{version}}"
	if uv run --no-sync python scripts/installable --wait "{{minutes}}" "$req"; then
	  echo "published: v{{version}} is published and installable: $req"
	else
	  rc=$?
	  echo "published: v{{version}} is tagged and pushed, but $req is not yet installable from TestPyPI (above: why)"
	  exit "$rc"
	fi

# Ruff (blocking), then the licensing check (an SPDX header or a REUSE.toml declaration on every file)
lint:
	uv run --no-sync ruff check packages tests scripts
	uv run --no-sync reuse lint

# Sort imports and apply ruff's safe fixes; review the diff
lint-fix:
	uv run --no-sync ruff check --fix packages tests scripts

# Pyright in standard mode over the workspace; zero errors
typecheck:
	uv run --no-sync pyright

# The plugin's sources keep to the SDK's declared surfaces (the kit's own check, as a plugin
# author runs it); packages/okta-opa-plugin/tests/test_keeps_to_the_surface.py holds its sources
# and its tests to the same, inside `pytest`
surface-check:
	#!/usr/bin/env bash
	set -euo pipefail
	for p in {{packages}}; do
	  uv run --no-sync python -m cs_image_system.base.surface check "packages/$p/src"
	done

# The tests alone (`test` runs them after lint, the type check and the surface check)
pytest *ARGS:
	uv run --no-sync pytest {{ARGS}}

# Rewrite the instance suite's golden from a stubbed run of its fixture, on purpose,
# after an intended change to the emission; then read every rewritten file
golden-regen:
	uv run --no-sync python tests/regen_golden.py

# Nothing in the tree must be unsafe for the open internet (the system's own scanner)
public-safe *ARGS:
	uv run --no-sync cs-image-system public-safe --tree . --config tests/instance/fixture/cfg/_config.yml {{ARGS}}
