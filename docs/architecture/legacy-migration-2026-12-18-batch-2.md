# Legacy consolidation — batch 2: identifier invariant and local event priority

Baseline: Foundation 22226a906b53c4f3afdd034313f50d7f89f7036a; legacy uim 62ca6be30b0e44ec542df46ab64c1aba9af0189f; Framework 6430d3d7c7c69fe480d13498fb6b6bdce83ab6f0.

## Implementation decisions

| Concern / source | Owner | Disposition |
|---|---|---|
| Foundation core/datatypes/identifiers/typed.d | Foundation core | Fix: fromValue and raw value assignment use the same validation. Invalid text and UUID assignments preserve the prior state. |
| [Legacy event manager](https://github.com/UIMSolutions/uim/blob/62ca6be30b0e44ec542df46ab64c1aba9af0189f/lowlevel/events/uim/events/classes/events/manager.d) | Foundation oop | Migrate the intended ascending priority order and default priority 10 into existing Observer. Do not copy unfinished JSON callback registration, globals, or event tracking. |
| Legacy validation/helpers/validation.d | Foundation EMF/types | Defer byte-length/JSON-coercion behavior. EMF already validates Unicode scalar lengths; no parallel length rule added. |
| Legacy datatypes/datetime.d | Foundation types / Framework compatibility | Existing implementations cover seconds and legacy timestamp units. Defer canonical ownership until a coordinated Framework adapter and pin can be tested. |

## Contracts

- No new ID type, implicit coercion, or UUID-only policy. Empty text and nil UUID cannot be assigned; integer zero, negative signed values and full unsigned range are permitted. Composite key domain rules remain outside this change. Reset by assigning the default-initialized ID (not by assigning an invalid representation).
- This deliberately rejects previously accepted invalid assignments. Existing valid calls and nominal types remain unchanged. Review consumers that may have used invalid raw values as reset sentinels. Framework PR #28 handles JSON representation; it maps empty text to Id.init, not an assigned empty ID. No changes to JSON persistence in this batch.
- Existing Observer.subscribe(handler) signature and order preserved. Observer.subscribeWithPriority(handler, priority) adds priority ordering, ascending; equal priorities use registration order. Snapshot delivery semantics remain unchanged and new subscriptions during a callback apply to later publications. Exceptions propagate. Tokens are local. No global, cross-thread, asynchronous or distributed event bus or new dependency. Legacy original copyright retained in observer source.
- Prior PRs Foundation #70 and Framework #29 had all their respective CI workflows pass at the time of this review; leave them independent and unmerged. No changes to main, legacy repository, or dependency pins.

## Verification

Focused regression tests cover failed initial and subsequent raw assignments, valid text leading zeros, UUID, signed/unsigned integers and reset; event priority including extreme priorities, stable ties, unsubscribe and subscription during publication. Existing LDC/DMD root, core and oop tests and architecture checks are the acceptance gate. Downstream Framework and private ERP consumer validation remain necessary before release.
