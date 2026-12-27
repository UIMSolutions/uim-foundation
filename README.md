![DUB License](https://img.shields.io/dub/l/uim-foundation)
![DUB Version](https://img.shields.io/dub/v/uim-foundation)
![DUB Downloads](https://img.shields.io/dub/dm/uim-foundation) 
![DUB Score](https://img.shields.io/dub/score/uim-foundation)

# UIM Foundation

*The native foundation for modern D applications.*

Portable, modular and reusable libraries for D. Foundation is independent of UIM Framework, vibe.d and Neko. Apache-2.0.

## Status

Experimental 0.x APIs. The latest published non-prerelease is [v0.2.0](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.2.0), available in the [DUB registry](https://code.dlang.org/packages/uim-foundation). The [v0.2.0-rc.1](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.2.0-rc.1) tag remains historical validation evidence. See the [release record](docs/release-0.2.0.md).

## Build and test

Install LDC and DUB, then run from the repository root:

```sh
dub build --compiler=ldc2
dub test --compiler=ldc2
dub test --compiler=dmd
```

DMD is a secondary compatibility target. See [CI](.github/workflows/ci.yml). Every registered DUB subpackage must have explicit standalone build and test commands in CI; the static coverage guard detects missing, stale or duplicate commands.

## Modules

The core exports versioning, clock contracts, typed identifiers, UUID generation, enum-name parsing, optional values, typed results and structured validation. Additional packages: collections, numerics, strings, reflection, types, errors, oop, json, xml, plist, yaml, ini, i18n, emf and testing. All remain experimental.

```d
import uim.foundation : foundationVersion;
assert(foundationVersion.major == 0);
```

`foundationVersion` identifies the architecture baseline (0.1.0), not the DUB package version. Use the resolved DUB dependency graph for package version verification.

See [Reference Architecture 0.1](docs/architecture/reference-architecture.md), [migration plan](docs/architecture/migration.md) and [contribution rules](CONTRIBUTING.md).

# Architecture Principles



| ID          | Architecture Principle       |
| ----------- | ---------------------------- |
| UIM-FND-001 | Dependency Minimalism        |
| UIM-FND-002 | Platform Independence        |
| UIM-FND-003 | Transport Independence       |
| UIM-FND-004 | Compile-Time First           |
| UIM-FND-005 | Composition over Inheritance |
| UIM-FND-006 | Type Safety                  |
| UIM-FND-007 | Explicit Public APIs         |
| UIM-FND-008 | Backward Compatibility       |
| UIM-FND-009 | Testability                  |
| UIM-FND-010 | Deterministic Behavior       |
| UIM-FND-011 | Semantic Versioning          |
| UIM-FND-012 | Secure by Design             |

## Documentation and releases

See [documentation index](docs/index.md), [changelog](CHANGELOG.md), [compatibility policy](docs/compatibility.md), and [current release record](docs/release-0.2.0.md).
