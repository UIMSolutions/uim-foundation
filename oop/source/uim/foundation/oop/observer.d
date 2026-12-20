// SPDX-License-Identifier: Apache-2.0
// Priority and propagation semantics adapted from legacy uim.events.classes.events.manager and event.
// Copyright © 2017-2024 Ozan Nurettin Süel (aka UIManufaktur).
// One-shot listeners adapted from uim-base events/listener.d and dispatcher.d.
// Copyright © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur).
module uim.foundation.oop.observer;
import std.exception : enforce;

/// Synchronous local events. Subscription tokens belong to this instance.
/// Snapshot semantics: changes during delivery affect the next publication.
/// Lower priority values execute first; equal priorities retain registration order.
/// Single-owner, synchronous primitive; not a thread-safe or distributed event bus.
final class Observer(T) {
    alias Handler = void delegate(T);
    enum long defaultPriority = 10;
    // Share consumption state across snapshots, including reentrant delivery.
    private static final class OnceState { bool consumed; }
    private struct Entry { ulong token; Handler handler; long priority; OnceState onceState; }
    private Entry[] subscribers;
    private ulong nextToken = 1;
    ulong subscribe(Handler handler) {
        return subscribeWithPriority(handler, defaultPriority);
    }
    ulong subscribeWithPriority(Handler handler, long priority) {
        return insert(handler, priority, null);
    }

    /// Register a callback that can run at most once, even during reentrant
    /// delivery. It is consumed before invocation; throwing handlers are not
    /// retried. A stop request before delivery leaves it registered.
    ulong subscribeOnce(Handler handler, long priority = defaultPriority) {
        return insert(handler, priority, new OnceState);
    }

    private ulong insert(Handler handler, long priority, OnceState onceState) {
        enforce(handler !is null, "Observer handler required");
        enforce(nextToken != ulong.max, "Subscription token exhausted");
        auto token = nextToken++;
        // Insert after all equal-priority subscribers, preserving FIFO ties.
        size_t position = subscribers.length;
        foreach (i, entry; subscribers) {
            if (priority < entry.priority) { position = i; break; }
        }
        if (position == subscribers.length)
            subscribers ~= Entry(token, handler, priority, onceState);
        else
            subscribers = subscribers[0 .. position] ~ [Entry(token, handler, priority, onceState)]
                ~ subscribers[position .. $];
        return token;
    }
    bool unsubscribe(ulong token) {
        foreach (i, entry; subscribers) {
            if (entry.token == token) {
                subscribers = subscribers[0 .. i] ~ subscribers[i+1 .. $];
                return true;
            }
        }
        return false;
    }
    void publish(T event) {
        deliver(event, null);
    }

    /// Synchronously notify observers until stopRequested returns true.
    /// The caller owns the stop state (for example an event's propagation flag).
    /// The predicate is checked before each callback, including the first.
    /// Returns the number of callbacks actually invoked. The existing priority
    /// order, snapshot semantics and exception propagation remain unchanged.
    size_t publishUntil(T event, bool delegate() stopRequested) {
        enforce(stopRequested !is null, "Observer stop predicate required");
        return deliver(event, stopRequested);
    }

    private size_t deliver(T event, bool delegate() stopRequested) {
        auto snapshot = subscribers.dup;
        size_t delivered;
        foreach (entry; snapshot) {
            if (entry.onceState !is null && entry.onceState.consumed) continue;
            if (stopRequested !is null && stopRequested()) break;
            if (entry.onceState !is null) {
                // The stop predicate may itself initiate nested delivery.
                if (entry.onceState.consumed) continue;
                entry.onceState.consumed = true;
                unsubscribe(entry.token);
            }
            entry.handler(event);
            ++delivered;
        }
        return delivered;
    }
    size_t count() const { return subscribers.length; }
    void clear() { subscribers = null; }
}
unittest {
    import std.exception : assertThrown;
    auto observer = new Observer!int;
    int[] received;
    ulong second;
    observer.subscribe((int v) { received ~= v; observer.unsubscribe(second); });
    second = observer.subscribe((int v) { received ~= v*10; });
    observer.publish(2);
    observer.publish(3);
    assert(received == [2,20,3]);
    assert(observer.count == 1 && !observer.unsubscribe(second));
    assertThrown(observer.subscribe(null));
    observer.clear();
    assert(observer.count == 0);
}

unittest {
    auto observer = new Observer!int;
    int[] received;
    observer.subscribe((int v) { received ~= 1; }); // Default priority 10.
    observer.subscribeWithPriority((int v) { received ~= 2; }, 0);
    observer.subscribeWithPriority((int v) { received ~= 3; }, 10);
    auto last = observer.subscribeWithPriority((int v) { received ~= 4; }, long.max);
    observer.subscribeWithPriority((int v) { received ~= 5; }, long.min);
    observer.publish(0);
    assert(received == [5, 2, 1, 3, 4]);
    assert(observer.unsubscribe(last));
    received = null;
    observer.publish(0);
    assert(received == [5, 2, 1, 3]);

    auto snapshotObserver = new Observer!int;
    int[] snapshot;
    bool added;
    snapshotObserver.subscribe((int v) {
        snapshot ~= 1;
        if (!added) {
            added = true;
            snapshotObserver.subscribeWithPriority((int n) { snapshot ~= 2; }, -10);
        }
    });
    snapshotObserver.publish(0);
    assert(snapshot == [1]);
    snapshotObserver.publish(0);
    assert(snapshot == [1, 2, 1]);
}

unittest {
    import std.exception : assertThrown;
    auto observer = new Observer!string;
    string[] received;
    bool stopped;
    observer.subscribeWithPriority((string event) { received ~= "late:" ~ event; }, 20);
    observer.subscribeWithPriority((string event) {
        received ~= "first:" ~ event;
        stopped = true;
    }, -1);
    observer.subscribeWithPriority((string event) { received ~= "second:" ~ event; }, -1);

    assert(observer.publishUntil("001", () => stopped) == 1);
    assert(received == ["first:001"]);
    assert(observer.publishUntil("ignored", () => stopped) == 0);
    assert(received.length == 1);
    stopped = false;
    assert(observer.publishUntil("550e8400-e29b-41d4-a716-446655440000", () => false) == 3);
    assert(received[1] == "first:550e8400-e29b-41d4-a716-446655440000");
    assert(received[2] == "second:550e8400-e29b-41d4-a716-446655440000");
    assert(received[3] == "late:550e8400-e29b-41d4-a716-446655440000");
    assertThrown(observer.publishUntil("invalid", null));
    observer.publish("normal");
    assert(received[$-3 .. $] == ["first:normal", "second:normal", "late:normal"]);
}

unittest {
    auto observer = new Observer!ulong;
    ulong[] received;
    ulong second;
    bool first = true;
    observer.subscribe((ulong event) {
        received ~= event;
        if (first) {
            first = false;
            observer.unsubscribe(second);
            observer.subscribeWithPriority((ulong next) { received ~= next + 100; }, -1);
        }
    });
    second = observer.subscribe((ulong event) { received ~= event + 10; });
    assert(observer.publishUntil(0, () => false) == 2);
    assert(received == [0UL, 10UL]);
    assert(observer.publishUntil(7, () => false) == 2);
    assert(received == [0UL, 10UL, 107UL, 7UL]);
    observer.clear();
    assert(observer.publishUntil(0, () => false) == 0);
}

unittest {
    import std.exception : assertThrown;
    auto observer = new Observer!int;
    int[] received;
    auto token = observer.subscribeOnce((int v) { received ~= 1; }, -5);
    observer.subscribeWithPriority((int v) { received ~= 2; }, -5);
    observer.subscribe((int v) { received ~= 3; });
    observer.publish(0);
    observer.publish(0);
    assert(received == [1, 2, 3, 2, 3]);
    assert(observer.count == 2 && !observer.unsubscribe(token));
    assertThrown(observer.subscribeOnce(null));
}

unittest {
    auto observer = new Observer!int;
    int[] received;
    bool stopped;
    observer.subscribeWithPriority((int v) {
        received ~= 1;
        stopped = v == 0;
    }, 0);
    observer.subscribeOnce((int v) { received ~= 2; });
    assert(observer.publishUntil(0, () => stopped) == 1);
    assert(received == [1] && observer.count == 2);
    stopped = false;
    assert(observer.publishUntil(1, () => stopped) == 2);
    assert(received == [1, 1, 2] && observer.count == 1);
}

unittest {
    auto observer = new Observer!int;
    int[] received;
    observer.subscribeOnce((int v) {
        received ~= 1;
        observer.publish(1);
    }, 0);
    observer.subscribe((int v) { received ~= 2; });
    observer.publish(0);
    assert(received == [1, 2, 2] && observer.count == 1);

    // Reentrant stop predicate must not invoke a consumed registration twice.
    auto nested = new Observer!int;
    int calls;
    nested.subscribeOnce((int v) { ++calls; });
    assert(nested.publishUntil(0, () {
        nested.publish(1);
        return false;
    }) == 0);
    assert(calls == 1 && nested.count == 0);
}

unittest {
    import std.exception : assertThrown;
    auto observer = new Observer!int;
    observer.subscribeOnce((int v) { throw new Exception("one-shot failure"); });
    assertThrown(observer.publish(0));
    assert(observer.count == 0);
    observer.publish(0); // No retry after a failing callback.

    // Canceling a not-yet-reached registration does not invalidate this
    // publication's snapshot (the same rule as for normal registrations).
    int calls;
    ulong token;
    observer.subscribeWithPriority((int v) { observer.unsubscribe(token); }, 0);
    token = observer.subscribeOnce((int v) { ++calls; });
    observer.publish(0);
    observer.publish(0);
    assert(calls == 1 && observer.count == 1);
}
