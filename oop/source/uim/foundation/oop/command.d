// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.oop.command;
import std.exception : enforce;

/// A repeatable typed operation. No automatic retries or rollback.
struct Command(Input, Output) {
    alias Handler = Output delegate(Input);
    private Handler handler;
    this(Handler executeValue) {
        enforce(executeValue !is null, "Command handler required");
        handler = executeValue;
    }
    bool isAssigned() { return handler !is null; }
    Output execute(Input input) {
        enforce(isAssigned(), "Unassigned command");
        static if (is(Output == void)) handler(input);
        else return handler(input);
    }
}

/// A local batch of parameterless commands. Completed commands are removed.
/// On exception the failing command and later commands remain queued.
/// Callers decide whether retry is safe; partial side effects cannot be undone.
final class CommandQueue {
    alias Action = void delegate();
    private Action[] pending;
    private bool executing;
    void enqueue(Action action) {
        enforce(!executing, "Queue executing");
        enforce(action !is null, "Command required");
        pending ~= action;
    }
    size_t count() const { return pending.length; }
    void clear() { enforce(!executing, "Queue executing"); pending = null; }
    void executeAll() {
        enforce(!executing, "Queue executing");
        executing = true;
        scope(exit) executing = false;
        while (pending.length) {
            pending[0]();
            pending = pending[1 .. $];
        }
    }
}
unittest {
    import std.exception : assertThrown;
    auto command = Command!(int,int)((int v) => v+1);
    assert(command.execute(2)==3);
    int value;
    auto action = Command!(int,void)((int v) { value=v; });
    action.execute(9);
    assert(value==9);
    auto queue = new CommandQueue;
    int completed;
    bool fail = true;
    queue.enqueue(() { ++completed; });
    queue.enqueue(() { if (fail) throw new Exception("failed"); ++completed; });
    queue.enqueue(() { ++completed; });
    assertThrown(queue.executeAll());
    assert(completed==1 && queue.count==2);
    fail=false;
    queue.executeAll();
    assert(completed==3 && queue.count==0);
    queue.enqueue(() { queue.clear(); });
    assertThrown(queue.executeAll());
    assert(queue.count==1);
    queue.clear();
}
