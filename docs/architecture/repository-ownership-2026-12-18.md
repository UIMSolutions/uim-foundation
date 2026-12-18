# Repository ownership — 2026-12-18, batch 1

Baseline Foundation `21b21f2e7376b594b0043657583ecf36a1499b9a`; Framework `2a281d6ca47133c67f7220b615f720cfa6127a27`.

## Ownership
- Core: identifiers (including text and numeric IDs), clocks, options and transport-neutral primitives. Historical imports forward to canonical declarations.
- Collections: generic arrays, associative maps and algorithms. Framework retains compatibility import paths and adapters for differing legacy semantics.
- Strings: portable naming, conversion, case and trimming. Upper and stripText families are moved from Framework into this package, retaining Phobos behavior and scalar/array signatures.
- Types / numerics: value types, exact and approximate arithmetic respectively.
- Errors, reflection, OOP, EMF, JSON/XML/YAML, i18n and testing: portable implementation belongs to its named Foundation package. Framework owns persistence, transport, vibe.d JSON/BSON and service/UI/web integrations, adapters and runtime-specific policies.
- No reverse dependency. No new business-specific code in either repository.

## Changes
Upper and ordered trimming now have a canonical Foundation implementation. Framework companion change forwards old imports/calls. Existing core identifier exports were duplicated in the package import list; retain each export once, without changing declarations. YAML explicitly declares types even though the direct use is in a unit test. The static source scan now checks module paths and all non-Foundation UIM imports; direct internal imports must be explicitly declared in the corresponding DUB manifest. These are conservative static checks, not a D parser.

## Deferred
Existing Framework PRs #17–#20, #22, #23 and #26 cover further consolidation and baseline maintenance; Foundation #68 covers identifier consumer tests. Do not remove old modules, change nominal type identities or silently change persisted values. Finish candidate build and private ERP validation before integrating Framework. The initial inventory includes 181 Foundation D files and 1,392 Framework D files (including backlog, examples and tests); equal file names alone do not prove equivalence.
