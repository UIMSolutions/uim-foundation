# Error Handling Specification 0.1

Experimental. Review source: [legacy error library](https://github.com/UIMSolutions/uim-framework/tree/17f367de7604be61e919a3eaa17935577b0acf6b/errors). Inventory: 71 D modules. Detailed review of UIMError, IError, ERRORS and manifest showed UIMObject, JSON and logging coupling and legacy bitmask classifications. This is a new neutral contract, not a drop-in port. No legacy modules removed. Renderers, middleware, debugger nodes, factories and remaining modules require separate review. HTTP mapping, JSON rendering and logging belong in adapters.

ErrorCode is a case-sensitive ASCII identifier, 1–128 characters (letters, digits, dot, underscore, hyphen). ErrorInfo carries code, producer-selected message, category and severity; default is unassigned. No automatic timestamps or exception details. Codes are consumer-governed, categories are not HTTP status codes. ErrorInfo deliberately avoids the built-in D Error name.

Result!T distinguishes uninitialized, success and failure. Wrong-state access throws; failure requires an assigned ErrorInfo. Initial support is copyable default-initializable payloads, with shallow reference semantics. map propagates failure and callback exceptions, and rejects uninitialized values. UnitResult covers no-payload operations. ValidationResult treats warnings/info as nonblocking and returns copied issue arrays. Diagnostic is internal data; never automatically serialize it. FoundationException inherits Exception, not D Error; its generic message does not automatically disclose the detail. No conversion of arbitrary exceptions into public errors, no transport bindings.

CI: LDC/DMD, state and access tests, code validation, warning semantics and report copy isolation. Framework and AIS unchanged.
