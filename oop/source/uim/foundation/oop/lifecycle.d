// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.oop.lifecycle;
import std.exception : enforce;

enum LifecycleState { created, starting, running, stopping, stopped, failed }

/// Explicit synchronous lifecycle. Failed callbacks enter failed state.
/// Cleanup after partial startup failure is the component's responsibility.
final class Lifecycle {
    alias Action = void delegate();
    private Action startAction, stopAction;
    private LifecycleState current;
    this(Action onStart, Action onStop) {
        enforce(onStart !is null && onStop !is null,"Lifecycle callbacks required");
        startAction=onStart;
        stopAction=onStop;
    }
    LifecycleState state() const { return current; }
    bool start() {
        if(current!=LifecycleState.created && current!=LifecycleState.stopped)return false;
        current=LifecycleState.starting;
        scope(failure) current=LifecycleState.failed;
        startAction();
        current=LifecycleState.running;
        return true;
    }
    bool stop() {
        if(current!=LifecycleState.running)return false;
        current=LifecycleState.stopping;
        scope(failure) current=LifecycleState.failed;
        stopAction();
        current=LifecycleState.stopped;
        return true;
    }
}
unittest {
    import std.exception : assertThrown;
    int starts,stops;
    auto lifecycle=new Lifecycle(() { ++starts; },() { ++stops; });
    assert(!lifecycle.stop());
    assert(lifecycle.start() && !lifecycle.start());
    assert(lifecycle.stop() && !lifecycle.stop());
    assert(lifecycle.start() && starts==2 && stops==1);
    auto broken=new Lifecycle(() { throw new Exception("start failed"); },() {});
    assertThrown(broken.start());
    assert(broken.state==LifecycleState.failed && !broken.start());
    auto brokenStop=new Lifecycle(() {},() { throw new Exception("stop failed"); });
    assert(brokenStop.start());
    assertThrown(brokenStop.stop());
    assert(brokenStop.state==LifecycleState.failed);
}
