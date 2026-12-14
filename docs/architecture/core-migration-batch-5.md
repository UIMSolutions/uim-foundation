# Core migration batch 5: associative maps

Source: [Framework 17f367de7604be61e919a3eaa17935577b0acf6b](https://github.com/UIMSolutions/uim-framework/tree/17f367de7604be61e919a3eaa17935577b0acf6b/core/source/uim/core/containers/associative/maps). Copyright notices retained.

Four active legacy modules ported: check, set, every, pairs. hasValue corrected to compare values, not key/value tuples (fifth active module). get, filter, remove had commented-out implementations; selected contracts implemented anew, not counted as active legacy ports. convert and is_ are placeholders and remain deferred. No Framework code changed.

getValue defaults to V.init (not legacy Null!V; floating default may be NaN). tryGetValue distinguishes absence and leaves output unchanged. set, remove and filter are shallow copy operations; no deep clone or immutability guarantee. Missing keys skipped. Empty all/any semantics true/false respectively. Legacy pairs preserved, typed MapEntry/entries added. Iteration order is unspecified. Callbacks must not structurally mutate input. No external dependencies. Remaining legacy filter/remove overloads and sets deferred. Cumulative 32 active original modules addressed plus three formerly inactive map modules implemented anew. CI required.
