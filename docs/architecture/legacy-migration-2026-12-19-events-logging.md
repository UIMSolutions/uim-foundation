# Legacy local events and logging disposition — 2026-12-19

Source: UIMSolutions/uim commit `62ca6be30b0e44ec542df46ab64c1aba9af0189f`. Target baseline: Foundation `ddbdcd31d7f11a8412ffa670e4781aff69a6af49`, Framework `d7c273ca8a88388d20f68ac801f1a4589ed067bb`.

| Source | Destination and decision |
| --- | --- |
| `lowlevel/events/uim/events/classes/events/event.d` | Working stop flag; extract its behavior as opt-in `Observer.publishUntil` using caller-owned state. Do not copy UIMObject, untyped JSON payload or incomplete data getter. |
| `lowlevel/events/uim/events/classes/events/manager.d` | Priority already in Foundation (#71). Its dispatch loop is commented out; implement intended stop-before-next-listener behavior in existing observer. Do not introduce global manager, named registry, dynamic callback/result encoding, or duplicate scheduling. |
| `lowlevel/events/uim/events/classes/events/list.d` | Incomplete, unbounded event history; use existing collections or bounded application-level diagnostics if required. |
| Framework `oop/backlog/patterns/observers/` | Not a new target implementation. Leave backlog untouched; actual call-site compatibility to be reviewed after stable Foundation pin. |
| `lowlevel/logging/uim/logging/classes/loggers/{memory,multi,null_,file}.d` | Memory/multi log implementation missing or incomplete; prefer Phobos/vibe.d logger or test capture, and platform-specific log collection/rotation. No second logging subsystem in Foundation. |
| `lowlevel/logging/uim/logging/classes/formatters/{json,standard}.d` | Incomplete legacy formatting; Framework `service/.../infrastructure/logging/structured.d` already emits structured records with protected reserved keys. HTTP request wrapping and sinks remain Framework. |
| `lowlevel/logging/uim/logging/classes/loggers/logger.d` | Legacy formatting relies on mustache and loose JSON configuration; prefer explicit formatters and structured fields; no duplicate interpolation. |

The opt-in propagation control does not alter existing `publish` semantics. Callback execution is synchronous, local and ordered. Caller-owned stop state is checked before each callback; listener changes during a publication affect the next snapshot. No implicit identity assumptions: the generic payload may be numeric, text (including leading zeros), UUID values, or any application type. No distributed delivery or thread-safety claim. Apache 2.0 provenance preserved in the observer.

Regression tests include priority/tie order, initially stopped publication, interruption, null predicate, ordinary publish, zero subscribers, numeric and textual payloads and mutation during delivery.
