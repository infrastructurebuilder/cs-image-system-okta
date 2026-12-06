# cs-image-system-okta

The Okta identity plugin for
[cs-image-system](https://github.com/infrastructurebuilder/cs-image-system-3).
A configuration's groups become managed Okta Privileged Access (OPA) groups,
with their resource groups, login projects, security policies and enrollment
tokens. Its users become lookups of people already in Okta. The plugin bakes
the OPA server agent into a base image, activates it for an instance's owning
group, and keeps the server registry and the CI login policy. It moved here,
with its history, from the system's repository (spec 008), and releases on
its own version line from 0.2.0.

## The plugin

One distribution:

| Distribution | Import package | Provides | Entry points |
| --- | --- | --- | --- |
| [`cs-image-system-okta-opa-plugin`](packages/okta-opa-plugin/README.md) | `cs_image_system.okta_opa_plugin` | the `okta-tf` and `okta-tf-ro` group and user builders, the `okta` identity type and its enrollment, the gid shim, the OPA server registry, the login proof and the CI login policy; the Okta section of the bootstrap; its Terraform module, as package data | `cs_image_system.plugins.group`: `okta_opa_plugin`; `cs_image_system.bootstrap`: `okta`; `cs_image_system.commands`: `okta_opa_plugin` (`workload`, `verify login`); `cs_image_system.modules`: `modules` |

It depends on the parts of the system's SDK it uses (the contract, the kit
and the Terraform libraries) by range, never on an exact release.

## Installing

An operator installs the plugin through the system's own `okta` extra,
beside the extras of the tree's runtimes, by the one install form the
system's operations guide gives:
[OPERATIONS.md, "Installing a release"](https://github.com/infrastructurebuilder/cs-image-system-3/blob/develop/docs/OPERATIONS.md#installing-a-release).
It is not written out here because until 1.0 every release of the
system after 0.1.12, and of this plugin after 0.2.1, is on TestPyPI
alone: the bare `uv tool install 'cs-image-system[okta]'` reads PyPI
and installs 0.1.12, with the plugin as it was before it moved here.

In the system's tree the extra names the plugin by a range on its
releases; each release of the system pins it exactly, at the plugin's
newest TestPyPI release inside that range, so a new release of the
plugin reaches an install with the system's next release.

## Building and testing

The [`Justfile`](Justfile) is the one entry point; `just --list` names
every target.

```sh
just init          # once, idempotent: the environment exactly as uv.lock has it
just test          # lint, the type check, the surface check, the plugin's own tests, the instance tests and the golden
just full-test     # `test`, then both ends of the ranges and the standard-aws starter rendered, validated and dry-run
just lock          # lock after a floor moves in pyproject.toml, once the floors can be installed
just lock-upgrade  # move uv.lock to the newest releases the ranges allow, and sync to it
```

TestPyPI lists a release minutes before it serves it, so these commands
first wait, ten minutes at most, until what they ask for can be installed
([scripts/installable](scripts/installable)): `just lock` waits for the
floors of the system's names in [pyproject.toml](pyproject.toml), and
`just lock-upgrade` for the newest release their ranges allow, before they
lock; `just init`, and `just lock-upgrade` before it syncs, wait for every
version `uv.lock` takes from TestPyPI. Versions long published cost one
wait of thirty seconds. A release TestPyPI has not listed at all cannot be
waited on, and `just lock-upgrade` then keeps the older one; `just full-test`'s legs resolve afresh
without a wait ([docs/RELEASING.md](docs/RELEASING.md) says each wait).

Everything of the system the plugin needs comes from the package index
by range. The SDK comes as the plugin's own dependencies. The command line,
its test kit and the core plugins the fixture declares make up the
workspace's `dev` group ([pyproject.toml](pyproject.toml)). Nothing here
reads another repository's checkout.

`just test` runs against `uv.lock`, so a run is the same on every
machine, but it is only as new as the lock. `just full-test` tests both
ends of the ranges without writing the lock: the low end at the oldest
releases they allow, and the high end in a scratch copy resolved afresh
to the newest, the system's `.dev` releases on TestPyPI among them. The
high end also says which of the system's names the lock is behind. Run
`just lock-upgrade` when it does, and at each release of the SDK or the
system; then `just test`, and if the golden moves, `just golden-regen`
and read every rewritten file.

The tests run under the test kit's strict session: a run that collects
nothing or skips anything fails. The plugin's own tests
([packages/okta-opa-plugin/tests](packages/okta-opa-plugin/tests)) need
nothing but the SDK and the test kit. The instance tests
([tests/instance](tests/instance)) drive stubbed runs over the suite's own
fixture ([tests/instance/fixture](tests/instance/fixture)) and compare the
emission with its golden ([tests/instance/golden](tests/instance/golden)).
After an intended change to the emission, `just golden-regen` rewrites the
golden; read every rewritten file before committing it.

### Why the instance tests need the AWS family

An identity's work on a machine can only be shown on a machine: the
enrollment at launch, the activation in the bake, the login proof. So the
instance suite declares a cloud for its machines to run on. Today that is
the AWS family, installed from the index by the workspace's `instance`
dependency group, and nowhere else: the plugin itself never depends on it,
and [tests/test_aws_only_in_instance.py](tests/test_aws_only_in_instance.py)
holds it there. The cloud may change. The AWS stubs are the AWS family's
own, published with its runtime package as
`cs_image_system.aws_runtime.testing` (from 0.1.18.dev1); the family is
moving to its own repository,
[infrastructurebuilder/cs-image-system-aws](https://github.com/infrastructurebuilder/cs-image-system-aws).

Nothing in these tests reaches Okta, OPA or AWS. The Okta credentials a
load checks for are dummies, since a load only reads that they are set.
CI's dispatched `lookup` job is the one exception: a read-only lookup
against the OPA team, run by hand, with the team's key pair as secrets.

## Releasing

```sh
just release <part>                 # full-test, then a commit and the tag v<version>
git push origin HEAD v<version>     # the tag's push publishes it
just published <version>            # waits until the package can be installed from TestPyPI
```

`<part>` is `major`, `minor`, `patch` or an explicit version. The release
moves the plugin's number, refuses any version either index ever held for
the plugin (every 0.1.x, released from cs-image-system-3, among them), runs
`full-test`, builds, then commits and tags `v<version>`. `yes` as a third
argument is the dry form: the plan, with nothing changed. `just published`
waits until what the tag's push published can be installed, so the system's
next lock or take of the plugin needs no rerun.

Pushing the tag publishes the release: the `Publish` workflow uploads it to
TestPyPI (alone until 1.0: PyPI keeps its last versions), by trusted publishing, so no
upload token is stored anywhere. [docs/RELEASING.md](docs/RELEASING.md) says
how that trust is set up on each index and in the repository, and what a
fork must change to publish under a name of its own.

## Documents

- [docs/CONFIGURATION.md](docs/CONFIGURATION.md): the fields of the Okta
  group and user builders, the one source for them.
- [docs/RELEASING.md](docs/RELEASING.md): how a release is cut and
  published, setting up trusted publishing, and releasing a fork.
- The [plugin's README](packages/okta-opa-plugin/README.md): the plugin
  in depth, from what it registers to how it fails.
- The system's documents for everything else: the
  [operations guide](https://github.com/infrastructurebuilder/cs-image-system-3/blob/develop/docs/OPERATIONS.md),
  the rest of the
  [configuration reference](https://github.com/infrastructurebuilder/cs-image-system-3/blob/develop/docs/CONFIGURATION.md),
  and how a provider depends on the SDK
  ([WRITING_A_PROVIDER.md](https://github.com/infrastructurebuilder/cs-image-system-3/blob/develop/docs/WRITING_A_PROVIDER.md#how-it-depends-on-the-sdk)).

## Licence

Apache-2.0 ([LICENSE](LICENSE)). Every file carries an SPDX header or is
declared in [REUSE.toml](REUSE.toml); `just lint` runs `reuse lint`.
