# Quickstart: proving the installable rule

Run from this repository's root, with cs-image-system's virtual
environment off the `PATH`. Each box's last line is its check.

## 1. The question and the wait, under a stand-in (SC-003)

```sh
# 1 -- box 1 of 3 -- v1
just pytest tests/tooling/test_installable.py
```

Expected: passes; no call to TestPyPI.

## 2. The real question, read-only, against TestPyPI

```sh
# 2 -- box 2 of 3 -- v1
uv run --no-sync python scripts/installable 'cs-image-system-okta-opa-plugin==0.2.1'; echo "exit $?"
```

Expected: `exit 0` (0.2.1 is published). Asking `==0.0.0` instead gives
`exit 1` and the installer's reason.

## 3. The acceptance tests (SC-001, SC-002 wait on the next real use)

```sh
# 3 -- box 3 of 3 -- v1 -- about 2 minutes
just test
```

Expected: passes, none skipped. SC-001 and SC-002 are recorded at the
next floor move and the next release (`just published <version>`).
