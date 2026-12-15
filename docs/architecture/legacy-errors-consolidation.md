# Phase 2.6 — Errors consolidation

Reviewed [Legacy DError](https://github.com/UIMSolutions/uim/blob/62ca6be30b0e44ec542df46ab64c1aba9af0189f/lowlevel/errors/uim/errors/classes/errors/error.d), its IError interface and ERRORS bitmask, [Framework UIMError](https://github.com/UIMSolutions/uim-framework/blob/17f367de7604be61e919a3eaa17935577b0acf6b/errors/source/uim/errors/classes/errors/error.d), its interface and ERRORS bitmask, and Foundation Result and ValidationResult at 354a439009a9ce632dac99055dd38eec5f57d7b7. Selected core contracts, not exhaustive renderer/middleware audit.

| Existing concern | Decision |
|---|---|
| DError/UIMError mutable classes, IObject inheritance | Value-like ErrorInfo struct, no base class |
| Legacy string code / Framework int code / size_t bitmask | Checked stable ErrorCode; no implicit translation of historic codes |
| log labels/severity | Keep logging policy outside Foundation |
| JSON attributes | Minimal typed ErrorContext: operation and correlationId |
| message | Diagnostic string, not trusted UI or public response text |
| file, line, trace, previous chain | Keep in diagnostics/logging adapters |
| timestamp | No implicit clock access in error creation |
| renderers, factories, middleware | Framework and transport adapters |
| Result(T,E) | Reuse unchanged through Outcome(T) alias |
| ValidationResult | Checked conversion of invalid result; preserve all issues including warnings |

Error codes use lowercase ASCII dot-separated segments beginning with a letter, followed by letters/digits/underscores. Code registration and uniqueness remain application responsibilities. Category is semantic, not HTTP status or retry policy. Unknown and invalid categories are rejected at construction. Default ErrorCode and ErrorInfo are invalid; failed try calls reset outputs. Outcome uses existing Result semantics, including uninitialized state; generic Result.err does not enforce validity of ErrorInfo, so callers must construct checked descriptors. Validation snapshots are copied, warning-only results are not errors. No exception interception, automatic retry, global registry, stack capture, transport serialization, secret redaction, or public message mapping. Context/message/validation fields require caller-side audience checks; do not expose raw diagnostic values across trust boundaries.

Tests cover malformed codes, invalid categories, default values, success/failure Result integration, validation warnings and errors, snapshot isolation and root exports. Existing LDC/DMD core CI applies. No external dependencies or legacy API removal. Compatibility adapters and application code mappings require separate consumer validation.
