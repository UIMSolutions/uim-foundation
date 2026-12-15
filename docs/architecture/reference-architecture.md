# UIM Foundation Reference Architecture 0.1

Status: 0.1.0 release candidate. Normative rules apply to Foundation code.

## Purpose and boundaries

Foundation supplies reusable native building blocks for D applications. Framework owns application lifecycle, HTTP, events, persistence adapters, web and UI5. Neko owns platform and business capabilities. Dependencies point downward only: Neko -> Framework -> Foundation -> D/Phobos. Foundation must not depend on Framework, Neko or vibe.d, directly or transitively.

## Architecture principles

| ID | Rule |
|---|---|
| UIM-FND-001 | Minimize and review dependencies; prefer Phobos. |
| UIM-FND-002 | Keep portable code independent of deployment platforms. |
| UIM-FND-003 | No HTTP, event bus or transport-specific contracts. |
| UIM-FND-004 | Prefer compile-time checks and reflection when appropriate. |
| UIM-FND-005 | Prefer composition to deep inheritance. |
| UIM-FND-006 | Preserve type safety; review trusted and system code. |
| UIM-FND-007 | Explicit public exports; no wildcard re-export of Phobos. |
| UIM-FND-008 | Document compatibility and deprecation policies. |
| UIM-FND-009 | Unit and integration tests for supported behavior. |
| UIM-FND-010 | Deterministic behavior where applicable; inject clocks/randomness when needed. |
| UIM-FND-011 | Semantic Versioning; 0.x means evolving API. |
| UIM-FND-012 | Secure defaults, dependency review and bounded inputs. |

## Package boundaries

| Package | Responsibility | State |
|---|---|---|
| core | Small transport-neutral primitives | Experimental |
| types | Value types and conversions | Experimental |
| collections | Generic data structures | Experimental |
| reflection | Traits, UDAs, compile-time inspection | Experimental |
| errors | Transport-neutral error contracts | Experimental |
| oop | Reusable object and composition patterns | Experimental |
| json, xml, yaml | Serialization and parsing | Experimental |
| i18n | Locale and translation primitives | Experimental |
| emf | Metamodel and model management | Experimental |
| testing | Test utilities | Experimental |
| strings | Text and naming operations | Experimental |
| numerics | Approximate mathematical operations | Experimental |

A package must have a demonstrated independent responsibility before creation. JSON/XML/YAML may use reviewed parser dependencies, but no runtime-specific JSON or BSON types may leak into core. The dependency graph must remain acyclic.

## Layout and API

Each package uses its own dub.sdl, source/uim/foundation/<package>/, README and optional tests/examples. The root is a convenience library. New APIs use the uim.foundation namespace to avoid duplicate symbols during migration. Compatibility forwarding modules, when needed, belong in Framework and must be tested against existing consumers.

## Quality and release gates

LDC on Linux is the initial reference environment; DMD is a compatibility target. CI builds/tests root and all registered subpackages and checks forbidden dependencies/imports and tracked build output. Cross-platform support must be verified before claims. Before 1.0 require compatibility tests, documented APIs, security review, reproducible release process and a migration guide.
