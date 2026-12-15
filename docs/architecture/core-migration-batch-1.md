# Core migration batch 1

Source: [UIM Framework 17f367de7604be61e919a3eaa17935577b0acf6b](https://github.com/UIMSolutions/uim-framework/tree/17f367de7604be61e919a3eaa17935577b0acf6b/core/source/uim/core), Apache-2.0. Original notices retained where present. Source paths below are relative to core/source/uim/core/.

| Source module | Decision |
|---|---|
| constants/sort.d | Port: replace umbrella import and diagnostic mixins; retain API and existing tests |
| datatypes/booleans/toggle.d | Port: replace umbrella import and diagnostic mixins; retain API and existing tests |
| datatypes/booleans/translate.d | Port: replace umbrella import and diagnostic mixins; retain API and existing tests |
| datatypes/strings/startswith.d | Port: replace umbrella import and diagnostic mixins; retain API and existing tests |
| datatypes/strings/endswith.d | Port: replace umbrella import and diagnostic mixins; retain API and existing tests |
| datatypes/doubles/fuzzy.d | Defer: review NaN and extreme integer conversion behavior |
| datatypes/uuids/nulls.d | Defer: review validation and UUID API |

216 D files inventoried by path; seven inspected by content, five selected. Other modules are not yet classified. No Framework code removed or changed. New namespace uim.foundation.core; no compatibility forwarding yet. Root convenience entry point remains version-only. Explicit core imports are preferred. Empty string or empty input returns false in prefix/suffix predicates, preserving legacy behavior. CI must verify compatibility.
