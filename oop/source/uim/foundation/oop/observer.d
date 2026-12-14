// SPDX-License-Identifier: Apache-2.0
module uim.foundation.oop.observer;
import std.exception : enforce;

/// Synchronous local events. Subscription tokens belong to this instance.
/// Snapshot semantics: changes during delivery affect the next publication.
final class Observer(T) {
    alias Handler = void delegate(T);
    private struct Entry { ulong token; Handler handler; }
    private Entry[] subscribers;
    private ulong nextToken = 1;
    ulong subscribe(Handler handler) {
        enforce(handler !is null, "Observer handler required");
        enforce(nextToken != ulong.max, "Subscription token exhausted");
        auto token = nextToken++;
        subscribers ~= Entry(token, handler);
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
        auto snapshot = subscribers.dup;
        foreach (entry; snapshot) entry.handler(event);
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
