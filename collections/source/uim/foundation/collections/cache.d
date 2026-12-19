// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2025 Ozan Nurettin Süel (aka UIManufaktur)                                                  *
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.         *
* Authors: Ozan Nurettin Süel (aka UIManufaktur)                                                                *
*****************************************************************************************************************/
module uim.foundation.collections.cache;

import core.time : Duration, MonoTime;
import std.exception : enforce;

/// Bounded, process-local cache with a fixed time-to-live after each successful put.
/// Callers supply monotonically nondecreasing times from the same clock.
/// No I/O, implicit synchronization, serialization or background tasks.
/// Keys retain their original types. Values use ordinary D assignment semantics
/// (references and slices are not deep-copied).
final class MemoryCache(K, V) {
    private struct Entry {
        V value;
        MonoTime writtenAt;
    }

    private Entry[K] items;
    private size_t limit;
    private Duration lifetime;

    this(size_t capacity, Duration ttl) {
        enforce(capacity > 0, "Cache capacity must be positive");
        enforce(ttl > Duration.init, "Cache TTL must be positive");
        limit = capacity;
        lifetime = ttl;
    }

    /// Maximum number of physically stored entries.
    size_t capacity() const { return limit; }

    /// Includes expired entries not yet removed by lookup or purge.
    size_t storedCount() const { return items.length; }

    private bool expired(ref const Entry entry, MonoTime now) const {
        return now - entry.writtenAt >= lifetime;
    }

    /// Inserts or replaces a key and refreshes its TTL. If full, expired entries
    /// are reclaimed first. Returns false if all slots are occupied by live keys;
    /// never silently evicts a live entry.
    bool put(K key, V value, MonoTime now) {
        if (key !in items && items.length == limit) {
            purgeExpired(now);
            if (items.length == limit)
                return false;
        }
        items[key] = Entry(value, now);
        return true;
    }

    /// On a miss or expiry, leaves value unchanged. Reads do not refresh TTL.
    bool tryGet(K key, MonoTime now, ref V value) {
        auto found = key in items;
        if (found is null)
            return false;
        if (expired(*found, now)) {
            items.remove(key);
            return false;
        }
        value = found.value;
        return true;
    }

    /// Physically removes a stored entry, even if it is already expired.
    bool remove(K key) { return items.remove(key); }

    /// Removes expired entries and returns the number removed.
    size_t purgeExpired(MonoTime now) {
        K[] stale;
        foreach (key, ref entry; items)
            if (expired(entry, now))
                stale ~= key;
        foreach (key; stale)
            items.remove(key);
        return stale.length;
    }

    void clear() { items = null; }
}

unittest {
    import core.time : msecs;
    import std.exception : assertThrown;
    auto start = MonoTime.currTime;
    assertThrown(new MemoryCache!(string, int)(0, 10.msecs));
    assertThrown(new MemoryCache!(string, int)(1, 0.msecs));
    assertThrown(new MemoryCache!(string, int)(1, -1.msecs));

    auto cache = new MemoryCache!(string, int)(2, 10.msecs);
    assert(cache.capacity == 2 && cache.storedCount == 0);
    assert(cache.put("001", 0, start));
    assert(cache.put("1", 1, start));
    assert(!cache.put("third", 3, start + 1.msecs));
    int value = 99;
    assert(cache.tryGet("001", start + 2.msecs, value) && value == 0);
    assert(cache.tryGet("1", start + 2.msecs, value) && value == 1);
    assert(cache.put("1", 2, start + 5.msecs));
    assert(cache.storedCount == 2);
    // Expiration is inclusive and reads have not refreshed "001".
    assert(!cache.tryGet("001", start + 10.msecs, value) && value == 1);
    assert(cache.tryGet("1", start + 10.msecs, value) && value == 2);
    assert(cache.put("third", 3, start + 10.msecs));
    // Full insertion reclaims the now expired "1", not "third".
    assert(cache.put("fourth", 4, start + 15.msecs));
    assert(cache.storedCount == 2);
    assert(!cache.tryGet("1", start + 15.msecs, value) && value == 2);
    assert(cache.purgeExpired(start + 20.msecs) == 1);
    assert(cache.remove("fourth") && !cache.remove("fourth"));
    assert(cache.storedCount == 0);
    assert(cache.put("x", 5, start + 20.msecs));
    cache.clear();
    assert(cache.storedCount == 0);
}

unittest {
    import core.time : seconds;
    import std.uuid : UUID;
    auto now = MonoTime.currTime;
    auto numeric = new MemoryCache!(long, string)(2, 1.seconds);
    assert(numeric.put(0, "zero", now));
    assert(numeric.put(-1, "negative", now));
    string value;
    assert(numeric.tryGet(0, now, value) && value == "zero");
    assert(numeric.tryGet(-1, now, value) && value == "negative");
    // The cache does not impose identifier validation or stringify UUID keys.
    auto uuid = new MemoryCache!(UUID, string)(1, 1.seconds);
    assert(uuid.put(UUID.init, "nil key", now));
    assert(uuid.tryGet(UUID.init, now, value) && value == "nil key");
}
