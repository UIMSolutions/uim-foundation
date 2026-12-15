# Advanced OOP patterns 0.1

Experimental. Reviewed legacy backlog observer subject, command queue/history, base chain handler and state machine at [17f367d](https://github.com/UIMSolutions/uim-framework/tree/17f367de7604be61e919a3eaa17935577b0acf6b/oop/backlog/patterns). New contracts, not drop-in migration. No legacy code removed.

Observer: synchronous local subscription order, duplicate callbacks permitted with distinct instance-local tokens; snapshot delivery means unsubscribe during publish affects later publishes, including nested publishes. Exceptions propagate and stop current delivery. No distributed events or delivery guarantees. Reentrant publication allowed; application must avoid recursion loops.

Command: typed delegate, default unassigned. Queue removes each successfully completed action; failing action and remaining actions stay queued. No automatic retry, undo, rollback, persistence or idempotency guarantee. Mutation and recursive execution during queue execution rejected.

HandlerChain: ordered first-match, snapshot of handlers. Declining handlers cannot replace output slot; referenced objects and external side effects are not rolled back. Exceptions propagate.

StateMachine: enum states/events, explicit deterministic transitions, duplicate source/event rejected, invalid initial states rejected, unsupported event leaves state unchanged. No guards, persistence, actions or distributed workflow semantics yet.

Lifecycle: created -> starting -> running -> stopping -> stopped; restart supported from stopped; callback failure enters failed, no automatic recovery or cleanup. Reentrant start/stop during transition rejected. All components unsynchronized; external ownership/synchronization required. No external dependencies. Composite, Visitor, Prototype, Mediator and DI deferred. CI required.
