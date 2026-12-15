# Legacy core consolidation — Phase 2, slice 1

Status: proposed, 2026-12-15. This is a bounded first extraction, not the complete semantic audit of all core modules.

## Baselines

- [Legacy uim](https://github.com/UIMSolutions/uim/tree/62ca6be30b0e44ec542df46ab64c1aba9af0189f/baselevel/core): 75 D files.
- [Framework](https://github.com/UIMSolutions/uim-framework/tree/17f367de7604be61e919a3eaa17935577b0acf6b/core): 216 D files.
- [Foundation](https://github.com/UIMSolutions/uim-foundation/tree/6d24cc095cf6383974758a9fd057d6f02b648433/core): 6 D files.

## Function-level review (selected modules)

| Legacy / Framework behavior | Foundation disposition |
|---|---|
| isUUID(string,bool) in legacy datatypes/uuid.d and Framework datatypes/uuids/nulls.d | Extract strict isUuidText; no implicit trimming, no broad imports. Canonical ASCII syntax only. |
| isNull(UUID), isNullUUID(UUID) and NULLUUID | Consolidate as isNilUuid; Phobos UUID default is nil. |
| toStringCompact(UUID) in both UUID conversion implementations removes underscores rather than hyphens | Correct as compactUuid; format 32 hex characters. |
| toUUID(string) trims and parses; UUID array conversions | Prefer Phobos UUID constructor and standard algorithms; defer compatibility wrappers. |
| Legacy toUUID(Json), JSON boolean/integer helpers | Keep transport/serialization-specific functions outside this slice. |
| Existing UuidGenerator.newId and Id!kind | Retain unchanged; IDs are not credentials. |
| toggle(bool), translateTo(T), Framework toggle(bool[]) | Prefer native negation, conditional expression and Phobos map; no extra API now. |
| fuzzy/toFuzzy, Framework fuzzy operators | Defer numerical contract review, overflow, NaN and release-mode validation. |
| Legacy array membership/count/position helpers and Framework chunks | Prefer Phobos where equivalent; review semantic and overflow differences separately. |
| Existing Foundation enum parser | Retain name-only behavior; do not silently accept enum wire values. |

Source attribution: legacy baselevel/core/uim/core/datatypes/uuid.d and Framework core/source/uim/core/datatypes/uuids/{nulls,convert}.d at the commits above. Original copyright and Apache-2.0 retained.

## Public API and compatibility

Export isUuidText, compactUuid and isNilUuid from both Foundation entry points. Strict syntax rejects whitespace, braces, missing hyphens and non-hex characters. Nil is syntactically valid; no version or variant restriction is imposed. No compatibility alias is added in the old repositories. Existing Foundation APIs remain unchanged.

## Verification

Unit tests cover canonical/lowercase/uppercase/nil UUIDs, malformed input, compact formatting, generated IDs and public exports. Existing CI is configured for LDC and DMD. No local D compiler was available during authoring; CI results must be checked before merging. No claim of complete function coverage across all 297 source files.

Next: review portable collections, numeric helpers and neutral errors in separate PRs; then introduce compatibility forwarding only after consumer tests.
