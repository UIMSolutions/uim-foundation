# uim-foundation:errors

Experimental transport-neutral contracts. No external dependencies.

```d
import uim.foundation.errors;
auto result = Result!int.failure(ErrorInfo(ErrorCode("product.missing"), "Not found", ErrorCategory.notFound));
assert(result.isFailure);
```

Result.init is uninitialized, not success. Use ErrorInfo (not Error, which conflicts with D's fatal Error type). Expected failures use Result; exceptions propagate unless explicitly handled. Validation reports support warning-only success. Diagnostic details are internal, and no automatic serialization is supplied.

Build: `dub build :errors --compiler=ldc2`; test: `dub test :errors --compiler=ldc2`.

Prefer this package for new structured error contracts. Explicit adapters for legacy Core errors, results and validation reports reject lossy conversions. See [consolidation specification](../docs/architecture/error-handling-consolidation-0.1.md).
