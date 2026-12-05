# Releasing the Okta plugin

A release of `cs-image-system-okta-opa-plugin` takes three commands and no
secret:

```sh
just release <part|version>         # full-test, then a commit and the tag v<version>
git push origin HEAD v<version>     # the tag's push publishes it
just published <version>            # waits until the package can be installed from TestPyPI
```

The first runs on the operator's machine. It checks that the version is new
on both indexes, waits until the root manifest's floors on the system can be
installed from TestPyPI, runs `just full-test`, builds, commits if anything
changed, and tags. The second hands the tag to GitHub, and the `Publish`
workflow ([.github/workflows/publish.yml](../.github/workflows/publish.yml))
uploads the build to TestPyPI. The third waits, sixty minutes at most, until
the package at the new version installs from TestPyPI twice in a row, and
says so; the system's next lock or take of the plugin can follow at once.

TestPyPI lists a release minutes before every one of its cache nodes serves
it, so a command that asks for a release just published can fail and need a
rerun by hand. [scripts/installable](../scripts/installable) asks `uv`
itself, afresh and installing nothing, whether given versions can be
installed, every thirty seconds until two yes answers in a row, each package
asked alone. Exactly these are waited on:

- **the floors**: the lower bounds of the system's names in `pyproject.toml`,
  before `just lock` (after a floor moves) and the release's own `uv lock`,
  ten minutes at most;
- **the ranges**: the same requirements as written (for example
  `cs-image-system-system>=0.1.13.dev1,<0.2`), so `uv` asks for the newest
  each allows, before `just lock-upgrade` locks, ten minutes at most;
- **the lock's TestPyPI versions**: every version `uv.lock` takes from
  TestPyPI, before `just init` (which CI's jobs run) installs them, and
  before `just lock-upgrade` syncs to its new lock, ten minutes at most;
- **the release**: the plugin's package at the new version, by
  `just published <version>`, sixty minutes at most.

A wait changes nothing; at its bound it stops naming the package the
installer named, or that TestPyPI did not answer. A version that does not
exist looks to `uv` the same as one not yet served, so it is waited on to
the bound too. Two things are not waited on. A release TestPyPI lists but
does not yet serve is waited on before `just lock-upgrade` locks; one it
has not listed at all cannot be, and the lock then keeps the older one,
which `full-test`'s high-end leg reports. `full-test`'s
legs (the low end, the high end) resolve afresh from the index without a
wait, so the release cut minutes after the system's may still need its
`full-test` run again. A push, a tag or an upload is never retried.

**Until 1.0 every release goes to TestPyPI alone**, by the operator's
standing decision (cs-image-system-3 specification 013): `just release`
refuses `pypi` with exit 2, the `Publish` workflow has no PyPI job, and
PyPI keeps its last versions. The PyPI publisher and environment below
stay set up for 1.0.

The decision is lifted at 1.0 by one named change here, reviewed as
one: `scripts/release` gives up its refusal of `pypi` (`Declined`);
`.github/workflows/publish.yml` gains a `pypi` job after its
`testpypi` job, in the `pypi` environment; and the system's names go
back to PyPI, the `testpypi` sources in `pyproject.toml`'s
`[tool.uv.sources]` and the `index-pins` group removed, and the
`.dev` floors (`>=0.1.13.dev1`) of the system's names in its `dev`
and `instance` groups, with the comment that explains them, put back
to the line's final releases, then `uv lock`
(`tests/tooling/test_index_pins.py` goes with them). The
system's operations guide says the same for all three repositories
([OPERATIONS.md, "Releasing until 1.0"](https://github.com/infrastructurebuilder/cs-image-system-3/blob/develop/docs/OPERATIONS.md#releasing-until-10)).

No upload token is involved. The workflow uses **trusted publishing**: each
index has been told to accept uploads for this project from one GitHub
repository, one workflow file and one GitHub environment. The workflow proves
it is that workflow with a short-lived token GitHub issues to the job, so
there is no long-lived token to store, leak or rotate. This page says how
that trust is set up, so it can be set up again: by a new maintainer, after
a repository move, or by someone who forks this repository.

`just release 0.2.0 test yes` is the dry form: it says what it would do and
changes nothing.

## How the release decides where to upload

- **No token in the environment (the usual case):** the script uploads
  nothing. It tags, and the tag's push publishes.
- **A token in the environment** (`UV_PUBLISH_TOKEN`, or
  `TEST_PYPI_TOKEN`): the script uploads to the index
  named itself, before tagging. The workflow still runs on the tag's push,
  finds those files already on the index and skips them (`uv publish
  --index` checks the index it publishes to), and uploads only what is
  missing.

Either way, a version either index has ever listed is refused before
anything changes. An index never takes a second build under a version it
held, even a deleted one, so a version is never cut twice.

## Setting up trusted publishing

This is done once per index, by someone who is an **Owner** of the project on
that index. It needs no change to the repository: the workflow is already
written for it.

**Two names, not to be mixed up.** The project on each index is named after
the package, **`cs-image-system-okta-opa-plugin`**
([pypi.org](https://pypi.org/project/cs-image-system-okta-opa-plugin/),
[test.pypi.org](https://test.pypi.org/project/cs-image-system-okta-opa-plugin/)).
The repository on GitHub is **`cs-image-system-okta`**. There is no index
project called `cs-image-system-okta`. The project is where the publisher is
added; the repository's name is what the publisher form asks for.

| Name | What it is | Where it is used below |
| --- | --- | --- |
| `cs-image-system-okta-opa-plugin` | the project on PyPI and TestPyPI (`[project] name` in `packages/okta-opa-plugin/pyproject.toml`) | the project you open to add the publisher |
| `cs-image-system-okta` | the GitHub repository, under the owner `infrastructurebuilder` | the form's **Repository name** field |

If `cs-image-system-okta-opa-plugin` is not under **Your projects**, the
account signed in is not one of its owners; the publisher is added from an
account that is.

### 1. On PyPI

1. Sign in to [pypi.org](https://pypi.org) as an Owner of
   `cs-image-system-okta-opa-plugin`.
2. Open **Your projects**, find `cs-image-system-okta-opa-plugin` (not
   `cs-image-system-okta`, which is the repository), and choose **Manage**.
3. Choose **Publishing** in the project's menu.
4. Under **Add a new publisher**, choose the **GitHub** tab and fill in:

   | Field | Value |
   | --- | --- |
   | Owner | `infrastructurebuilder` |
   | Repository name | `cs-image-system-okta` (the GitHub repository, not the project) |
   | Workflow name | `publish.yml` |
   | Environment name | `pypi` |

5. Choose **Add**. The publisher is listed under the project's publishers.

### 2. On TestPyPI

TestPyPI is a separate site with its own accounts and its own trust. Do the
same at [test.pypi.org](https://test.pypi.org), in the same project,
`cs-image-system-okta-opa-plugin`, with one difference:

| Field | Value |
| --- | --- |
| Environment name | `testpypi` |

The owner, repository name and workflow name are the same as for PyPI.

### 3. On GitHub

The environment names above must exist in the repository, because the index
checks the environment the job ran in.

1. In the repository on GitHub, open **Settings**, then **Environments**.
2. Choose **New environment**, name it `testpypi`, and choose **Configure
   environment**.
3. Do the same for `pypi`.
4. Optional, and recommended for `pypi`:
   - **Required reviewers**: name yourself, so every PyPI upload waits for
     your approval in the workflow run, after TestPyPI has taken it.
   - **Deployment branches and tags**: choose **Selected branches and tags**
     and add the tag rule `v*`, so only a release tag can use the
     environment.

Neither environment needs a secret.

### 4. Check it

Push a tag for a version that is new on both indexes, then watch the run:

```sh
GH_PAGER=cat gh run list --repo infrastructurebuilder/cs-image-system-okta --workflow publish.yml --limit 1
```

The `testpypi` job publishes; until 1.0 there is no `pypi` job.
A job that fails with `invalid-publisher` names the
claim the index did not recognise; compare it with the four fields above. A
repository, workflow file or environment that was renamed needs its
publisher entry changed to match.

## If you fork this repository

A fork can build and test everything as it is: CI needs no secret. It cannot
publish under this project's name, which belongs to the upstream project's
owners on both indexes. The `Publish` workflow therefore runs only in the
upstream repository (the `if: github.repository == ...` line of its `build`
job), so a fork's tag push does nothing until the fork makes it its own.

To release a fork under a name of its own:

1. **Choose a new distribution name** and write it in
   `packages/okta-opa-plugin/pyproject.toml` (`[project] name`) and in
   `NAMES` in [scripts/release](../scripts/release).
   - The name decides the plugin's **namespace**: the qualified form of its
     builder words. Today `cs-image-system-okta-opa-plugin` gives
     `okta-opa`, so a tree may write `okta-opa/okta-tf`. A new name gives a
     new namespace, and a tree that wrote the old qualified words must write
     the new ones (`tests/instance/test_qualified_words.py` names them).
     Bare words (`okta-tf`) are unaffected.
   - The system's `okta` extra (`cs-image-system[okta]`) installs the
     upstream plugin by its name. A fork's plugin is installed by its own
     name instead, for example
     `uv tool install cs-image-system --with <your-name>`, with the
     index options and version pin of the system's one install form
     ([OPERATIONS.md, "Installing a release"](https://github.com/infrastructurebuilder/cs-image-system-3/blob/develop/docs/OPERATIONS.md#installing-a-release)):
     until 1.0 every release of the system after 0.1.12 is on TestPyPI
     alone, and the line as it stands installs 0.1.12 from PyPI.
2. **Point the workflow at the fork**: change the repository named in the
   `if:` line of `.github/workflows/publish.yml` to `<you>/<your-repo>`.
3. **Register a pending publisher on each index.** A project that does not
   exist yet is set up from your account rather than from a project: on
   pypi.org, open **Your account**, then **Publishing**, then **Add a new
   pending publisher**. Fill in your new project name, your GitHub owner
   and repository, `publish.yml` and `pypi`. Do the same on test.pypi.org
   with `testpypi`. The first upload creates the project, with you as its
   owner, and turns the pending publisher into a normal one.
4. **Create the `testpypi` and `pypi` environments** in your repository, as
   in step 3 above.
5. **Release**: `just release <version>`, then push the tag, then
   `just published <version>`.

If you would rather upload with a token than set up trusted publishing,
export it as `UV_PUBLISH_TOKEN` (or `PYPI_TOKEN` / `TEST_PYPI_TOKEN`) when you
run `just release`. The script then uploads from your machine, and the
workflow, once pointed at your fork, only checks what is already there.
