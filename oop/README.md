# uim-foundation:oop

Experimental portable patterns: Registry, Factory, KeyedFactory, Builder, Specification and Strategy. No external dependencies or global singleton. Mutable instances are not thread-safe. Callbacks propagate exceptions; tryCreate reports missing registration only. Builder configurations are applied in place, not transactional. Specifications short-circuit and capture delegate values; captured mutable state remains shared. Default Strategy and Specification reject execution. Registry ordering unspecified.

Build: `dub build :oop --compiler=ldc2`; test: `dub test :oop --compiler=ldc2`.

```d
import uim.foundation.oop;
auto positive = Specification!int((int x) => x > 0);
auto even = Specification!int((int x) => x % 2 == 0);
assert(positive.andAlso(even).isSatisfiedBy(4));
```

## Advanced patterns

Observer provides synchronous local snapshot delivery in subscription order, fail-fast on exceptions. Command and CommandQueue provide explicit invocation and partial-progress batch execution; no automatic retry or undo. HandlerChain selects first accepting handler, with unchanged output on failure. StateMachine uses typed enum states/events and explicit transitions. Lifecycle manages start/stop and failed states. All require external synchronization if shared. See [Advanced OOP patterns 0.1](../docs/architecture/oop-advanced-specification-0.1.md).
