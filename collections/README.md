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
