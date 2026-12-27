# Changelog

## 0.3.0 (proposed; unpublished)

- Numerics: add bounded `tryAdaptiveSimpson` and `tryRomberg` to the canonical integration module and numerics umbrella. Invalid input, nonfinite intermediate results and exhausted budgets return failure and NaN; callback exceptions propagate. These are heuristic floating-point estimates, not certified error bounds or exact decimal business arithmetic.
- CI: guard explicit root and all 16 registered subpackage build/test commands, with five regression tests; preserve dual-compiler CI.
- Documentation: record further UIM Base retirement dispositions and verified prior release evidence. No new runtime dependency, identifier representation or persistence migration.
- See the [proposed release record](docs/release-0.3.0.md) for the exact validated baseline and outstanding gates. This is not a published release.

## 0.2.0 (published 2026-12-21)

Changes since published v0.1.1, based on the [55-commit candidate comparison](https://github.com/UIMSolutions/uim-foundation/compare/v0.1.1...v0.2.0-rc.1). [Stable v0.2.0](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.2.0) differs from its validated candidate only in five Markdown files. See the [release record](docs/release-0.2.0.md) for exact revisions and CI evidence.

### Added and consolidated

- Core: typed text, numeric, UUID and opt-in composite IDs, explicit assignment and conversion boundaries; generator and resource-ID validation, local event priorities and structured validation reports.
- Strings: portable casing and trimming ownership; package-boundary checks.
- Types: portable raster helpers and checked Unix timestamp units.
- Collections: bounded typed memory cache with explicit monotonic expiry.
- Numerics: checked numerical methods, vector/matrix operations, statistics, bounded optimization and Newton/secant solvers.
- INI: strict portable configuration profile; Plist: typed XML property lists and explicit JSON projection.
- JSON: exact document field matching and latest-revision selection for numeric and textual wire IDs.
- OOP: observer propagation control, one-shot registrations and bounded reversible history.
- EMF and Testing: explicit numeric identity assignment and Unicode scalar text-length validation.
- License notices retained; migration decisions and regression tests recorded in architecture documentation.

### Migration and compatibility

- Rebuild consumers; source forwarding and explicit conversion do not guarantee binary ABI, reflected names or persisted metadata compatibility. See [identifier consolidation](docs/architecture/identifier-consolidation-0.1.md).
- Raw numeric identity now includes zero; use explicit positive/nonzero domain constraints where necessary. Typed zero is assigned, unlike the default unassigned typed ID. Leading-zero strings remain strings, UUIDs keep their own representation, and composite keys require explicit codecs. See [entity validation migration](docs/architecture/uim-base-entity-validation-migration.md).
- Text-length validation counts Unicode scalars, not UTF-8 bytes; invalid UTF-8 is rejected.
- Revision selection rejects malformed or ambiguous selected revisions; text, numeric and UUID wire forms are not implicitly converted.
- INI and XML Plist intentionally implement bounded profiles. Plist legacy classes, coercing getters, binary format and exception hierarchy are not implemented as source-compatible APIs; JSON projection is not a lossless date/data round trip. See [property list migration](docs/architecture/uim-base-plist-migration.md).
- One-shot observer callbacks are consumed before invocation; synchronous callback errors propagate. Cache is bounded by entries, uses external synchronization when shared, and is not a distributed cache.
- No new claim of full standards compliance, persistence compatibility, security accreditation or support beyond verified environments.

## 0.1.1 (published 2026-12-17)

Bug-fix release: [published tag and notes](https://github.com/UIMSolutions/uim-foundation/releases/tag/v0.1.1). The predecessor baseline remains documented below.

## 0.1.0 (release candidate)

Initial consolidated Foundation baseline (batches 1–40).

- Core: version, clocks, IDs, UUIDs, enums, options and legacy outcomes.
- Collections: arrays, maps, stable distinct, counts and grouping.
- Strings: technical naming and legacy text operations with forwarding imports.
- Numerics: normalization, mapping, fuzzy membership and approximate comparisons.
- Types: exact fixed decimals, quantities, units, numeric ranges, identifiers, time, colors and geography.
- Reflection: compile-time inspection and field metadata.
- Errors: structured results, validation, diagnostics and explicit Core adapters.
- OOP: composition patterns, registries, commands, observers and lifecycle.
- JSON: bounded documents, mapping, patch/pointer and schema subset.
- XML: bounded parser, mapping, namespaces and XPath subset.
- YAML: bounded subset and explicit configuration overlays.
- I18N: catalogs, locale fallback and limited formatting.
- EMF: metadata, validation, relationships, change tracking, catalog export, fingerprints and descriptor compatibility.
- Testing: assertions, fixtures, builders and parameterized cases.
- CI: LDC/DMD on Linux, manifest graph and hygiene checks, documentation build.

No stable 1.0 API, full standards conformance, cross-platform certification, security accreditation or DUB publication is claimed.
