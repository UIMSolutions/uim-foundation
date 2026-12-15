# uim-foundation:collections

Experimental portable collection utilities; no external dependencies. Import `uim.foundation.collections` or `uim.foundation.collections.arrays`.

| Function | Contract |
|---|---|
| chunks | Slices alias input; zero size yields empty result |
| compact | Removes null references only |
| flatten | Concatenates one level; empty input supported |
| deduplicate | Removes adjacent repeats |
| unique | Removes global repeats in first-occurrence order |
| duplicates | Repeat counts (occurrences minus one); associative-array key semantics |
| without / withoutMany | Filter excluded values into a new array |

Use Phobos directly for ordinary range transformations, zip and partition. Avoid ambiguous wildcard imports if using Phobos unique alongside Foundation unique. The global unique and withoutMany implementations use linear searches; no performance guarantees yet.

```sh
dub build :collections --compiler=ldc2
dub test :collections --compiler=ldc2
```

## Maps

Import `uim.foundation.collections.maps` for associative-array helpers. Reads use explicit fallback or a boolean result. Set/remove/filter return shallow copies; nested references remain shared. Callback and entry order is unspecified. Legacy pairs returns single-entry maps; prefer typed entries for new code. No concurrent mutation guarantees.

```d
import uim.foundation.collections.maps;
auto stock = ["A": 0, "B": 4];
assert(getValue(stock, "A", -1) == 0);
assert(getValue(stock, "missing", -1) == -1);
auto updated = setValue(stock, "B", 5);
assert(stock["B"] == 4 && updated["B"] == 5);
```

## API consolidation

Use `counting` for hash-based counts, `arrays.distinct` for hash-based stable distinct/index operations, and `maps.keys` for shallow key selection/removal. Existing aliases and legacy import paths remain supported. `unique` retains equality-only semantics. See [Collections API consolidation](../docs/architecture/collections-api-consolidation-0.1.md).
