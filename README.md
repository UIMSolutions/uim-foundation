# UIM Foundation

*The native foundation for modern D applications.*

Portable, modular and reusable libraries for D. Foundation is independent of UIM Framework, vibe.d and Neko. Apache-2.0.

## Status

Version 0.1.0 release candidate. Experimental 0.x APIs; registry publication and release tag are separate release steps.

## Build and test

Install LDC and DUB, then run from the repository root:

```sh
dub build --compiler=ldc2
dub test --compiler=ldc2
dub test --compiler=dmd
```

DMD is a secondary compatibility target. See [CI](.github/workflows/ci.yml).

## Modules

The core exports versioning, clock contracts, typed identifiers, UUID generation, enum-name parsing, optional values, typed results and structured validation. Additional packages: collections, numerics, strings, reflection, types, errors, oop, json, xml, plist, yaml, i18n, emf and testing. All remain experimental.

```d
import uim.foundation : foundationVersion;
assert(foundationVersion.major == 0);
```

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

See [documentation index](docs/index.md), [changelog](CHANGELOG.md), [compatibility policy](docs/compatibility.md), and [release checklist](docs/release-0.1.0.md).
