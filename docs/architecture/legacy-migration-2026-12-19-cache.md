# Legacy migration — cache and logging review

Baselines: legacy `62ca6be30b0e44ec542df46ab64c1aba9af0189f`, Foundation `ee13b67c164dd9a2cf42f7b632cb096243fe2609`, Framework `6007f6828ad97e0de6431dfbc2ec8bef4718ee5d`. Supplement to [migration matrix](legacy-migration-2026-12-18.md).

| Legacy implementation | Successor / disposition |
|---|---|
| `lowlevel/caches/uim/caches/classes/engines/memory.d` | Adapt working associative-array storage (get/set/remove) into `uim.foundation.collections.cache.MemoryCache!(K,V)`. Legacy TTL configuration had no implemented expiry; add explicit monotonic expiration and a fixed entry capacity, not a purported compatible Memcached engine. |
| `lowlevel/caches/uim/caches/interfaces/engine.d` | Do not copy JSON-bound interface or pretend increment/decrement/group invalidation work. Those features need separate requirements and backend adapters. |
| Framework `oop/source/uim/oop/registries/cached.d` | Keep lazy factory registry distinct from TTL cache. The existing generic Foundation Registry provides registration, not expiry. |
| Framework `oop/source/uim/oop/repositories/engines/cached.d` | Empty module. Future repository adapter may consume Foundation cache after dependency pin is stable; invalidation on writes and transactional consistency need tests. |
| `lowlevel/logging/uim/logging/classes/loggers/memory.d`, `multi.d` | Both log methods are TODOs: no working capture/fan-out to migrate. Evaluate Phobos logging facilities first; Framework structured vibe logging is already implemented, keep it in Framework. |
| `baselevel/core/uim/core/io/file.d` | Prefer std.file and std.path; do not copy Linux-only slash concatenation or copy-then-delete move with unchecked same-file risk. Directory listing helpers are incomplete. |

No cache module in Foundation at baseline. Target path/name inventory and GitHub code search for MemoryCache and TTL found no corresponding implementation in either target (search is supplementary, not exhaustive). Standard associative arrays and core.time supply storage and monotonic time; no custom collection or timer implementation.

## Contract and limitations

- Typed keys are never stringified: numeric zero, leading-zero text and UUID representations are preserved; domain identifier validity remains the caller's responsibility.
- Fixed positive per-cache TTL and positive capacity. Expiration starts on successful write (replacement refreshes it), not read. At expiry a read misses and removes the entry. A full insertion purges expired entries and rejects if still full. No live-entry eviction.
- Explicit monotonic timestamps from a single clock, no sleeping tests or wall-clock logic. Purge is O(n); physical capacity is an entry count, not a memory-byte budget. Values follow D assignment semantics, including reference aliases. Instance is not thread-safe: synchronize externally if shared.
- No new DUB subpackage/dependencies, no re-export at root to avoid Foundation #73 overlap; exported from collections. No Framework pin change while #30/#31 overlap. Foundation #72 and #73 change disjoint paths. Legacy remains intact.

Tests: capacity, invalid configuration, replacement, exact boundary, non-refreshing reads, miss output preservation, full-cache reclamation, explicit purge and clear, numeric/text/UUID keys. Existing root and collections DUB builds/tests under both LDC and DMD and architecture/docs workflows are required. No local DUB/LDC binaries at authoring time. No merge before CI review.
