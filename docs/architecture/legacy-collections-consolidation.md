# Legacy collections consolidation — Phase 2, slice 2

Proposed, 2026-12-15. Selected function review; not a full semantic audit.

Sources: [legacy array helpers](https://github.com/UIMSolutions/uim/blob/62ca6be30b0e44ec542df46ab64c1aba9af0189f/baselevel/core/uim/core/containers/arrays/array_.d), [legacy map helpers](https://github.com/UIMSolutions/uim/blob/62ca6be30b0e44ec542df46ab64c1aba9af0189f/baselevel/core/uim/core/containers/maps/map.d), [Framework array helpers](https://github.com/UIMSolutions/uim-framework/tree/17f367de7604be61e919a3eaa17935577b0acf6b/core/source/uim/core/containers/sequential/arrays), [Framework map helpers](https://github.com/UIMSolutions/uim-framework/tree/17f367de7604be61e919a3eaa17935577b0acf6b/core/source/uim/core/containers/associative/maps). Original Apache-2.0 attribution retained.

| Reviewed functions | Decision |
|---|---|
| countValues, duplicates | frequencies, duplicateCounts; hash aggregation instead of repeated scans |
| unique, deduplicate | distinctStable; global first-occurrence order, not adjacent-only Phobos uniq |
| positions | indexPositions; size_t indices independent of platform word size |
| groupBy | groupCollect; hash grouping with key/value projections, unlike adjacent grouping |
| withKeys, newWithoutKeys | selectKeys, omitKeys; generic key types; at most one map duplication |
| hasValue, hasAllValues, hasAnyValues | use std.algorithm canFind/all/any |
| size, isEmpty, addValue, clear | use native array operations |
| countValue, filterValues | use std.algorithm count/filter |
| chunks | prefer std.range.chunks with explicit positive-size contract |
| sortedKeys | native keys plus std.algorithm.sort |
| getValue | native AA get/in |
| pairs | native AA byKeyValue |
| aggregate, partition, zip, indexof placeholders | no migration; use Phobos where applicable |
| renameKey(s) | defer until collision and atomicity policy defined |
| JSON-specific overloads | outside transport-neutral collections scope |

## Contracts

New outer arrays/maps; no deep copy of reference values. Hash keys must have consistent equality/hash and remain stable during use. Map iteration order unspecified; bucket and distinct output order preserved. No thread-safety guarantee; no external dependencies. Empty results may be null D containers. Missing map keys ignored; duplicate requested keys harmless. Expected linear hash aggregation under normal hash distribution, not worst-case guarantee.

## Verification

Run `dub test :collections --compiler=ldc2` and `dub test :collections --compiler=dmd`, root tests and architecture check. CI extended to compile and test subpackage. No claim of passing builds until executed. Existing legacy/Framework APIs remain unchanged. Future forwarding requires consumer tests and pinned dependency.

