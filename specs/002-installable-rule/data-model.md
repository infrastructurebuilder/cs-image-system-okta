# Data model: the installable rule

## A requirement asked

`<name>==<version>`, or a range. The floors are read from the root
`pyproject.toml`'s requirements on the system's packages
(`cs-image-system-*`), each as `<name>==<floor>`; the release's package is
`cs-image-system-okta-opa-plugin==<version>`.

## An answer

One of: installable (0), not yet (1), TestPyPI silent (2), refused (3)
([contracts/installable.md](contracts/installable.md)).

## A wait

| Field | Rule |
| --- | --- |
| interval | 30 seconds |
| bound | 10 minutes (locks, the install, the release's lock); 60 minutes (`just published`) |
| done | two answers 0 in a row |
| stops at once | an answer 3 |
| at the bound | exit 1, the last reason; nothing changed |
