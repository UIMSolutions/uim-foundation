# Core migration batch 2: string processing

Source: [UIM Framework 17f367de7604be61e919a3eaa17935577b0acf6b](https://github.com/UIMSolutions/uim-framework/tree/17f367de7604be61e919a3eaa17935577b0acf6b/core/source/uim/core/datatypes/strings). Original license notices retained.

Ported ten function modules: camelize, capitalize, classify, pascalize, humanize, underscore, pluralize, singularize, lower, delimit. Extracted the original irregular noun tables from package.d into inflection.d. Replaced umbrella imports and diagnostic mixins with explicit dependencies. Simplified classify's always-empty temporary without changing its lower camel-case result. Humanize uses ASCII character classification explicitly (legacy byte-oriented behavior; Unicode casing is not guaranteed). Original delimiter argument in camelize/pascalize remains accepted but ignored by the scalar implementation; custom delimiters require a separate compatibility decision. English inflection is heuristic, not a linguistic engine. Existing Framework code remains unchanged. Added regression tests; CI required.

Cumulative: 15 original function modules ported; one partial extraction from the old strings/package.d is not counted as a complete migrated module.
