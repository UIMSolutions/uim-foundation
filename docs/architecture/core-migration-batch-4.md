# Core migration batch 4: collections

Source: [Framework 17f367de7604be61e919a3eaa17935577b0acf6b](https://github.com/UIMSolutions/uim-framework/tree/17f367de7604be61e919a3eaa17935577b0acf6b/core/source/uim/core/containers/sequential/arrays). Original copyright notices retained; obvious "Apache false" license typo corrected to match repository Apache-2.0 license.

Seven modules ported: chunks, compact, flatten, deduplicate, duplicates, unique, without. Rewritten algorithms preserve documented behavior, with explicit corrections: flatten supports empty outer array and no trusted block; chunks avoids size arithmetic overflow; compact is constrained to nullable types and has working tests; duplicates counts with a single associative-array pass (key equality/hash semantics; NaN behavior not guaranteed). Global unique remains distinct from adjacent deduplicate. Tests rewritten to cover key contracts. No Framework code changed.

Inspected placeholders: zip, flattenmap, unzip, rotate, partition (no active implementation). Prefer Phobos where suitable; no migration counted. first/last inspected but deferred pending fallback and slice ownership contract review. Cumulative 27 original modules addressed, including 7 collections modules. No source removal in Framework or compatibility forwarding yet.
