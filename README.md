# UIM Foundation

*The native foundation for modern D applications.*

Portable, modular and reusable libraries for D. Foundation is independent of UIM Framework, vibe.d and Neko. Apache-2.0.

## Status

Initial development (0.1 architecture baseline); no stable API or published DUB release is claimed.

## Build and test

Install LDC and DUB, then run from the repository root:

```sh
dub build --compiler=ldc2
dub test --compiler=ldc2
dub test --compiler=dmd
```

DMD is a secondary compatibility target. See [CI](.github/workflows/ci.yml).

## Modules

The core exports versioning, clock contracts, typed identifiers, UUID generation, enum-name parsing, optional values, typed results and structured validation. Additional packages: collections, numerics, strings, reflection, types, errors, oop, json, xml, yaml, i18n, emf and testing. All remain experimental.

```d
import uim.foundation : foundationVersion;
assert(foundationVersion.major == 0);
```

See [Reference Architecture 0.1](docs/architecture/reference-architecture.md), [migration plan](docs/architecture/migration.md) and [contribution rules](CONTRIBUTING.md).
