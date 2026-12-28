// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.oop.statemachine;
import std.traits : EnumMembers;
import std.exception : enforce;

/// Explicit enum-based transition graph. No implicit transitions or I/O.
final class StateMachine(S,E) if (is(S == enum) && is(E == enum)) {
    private S current;
    private S[E][S] transitions;
    private static bool validState(S value) {
        foreach (member; EnumMembers!S) if(value==member)return true;
        return false;
    }
    private static bool validEvent(E value) {
        foreach (member; EnumMembers!E) if(value==member)return true;
        return false;
    }
    this(S initial) {
        enforce(validState(initial),"Invalid initial state");
        current=initial;
    }
    S state() const { return current; }
    bool allow(S from, E event, S to) {
        enforce(validState(from)&&validState(to)&&validEvent(event),"Invalid transition");
        auto existing=from in transitions;
        if(existing !is null && (event in *existing) !is null)return false;
        transitions[from][event]=to;
        return true;
    }
    bool canFire(E event) {
        auto outgoing=current in transitions;
        return outgoing !is null && (event in *outgoing) !is null;
    }
    bool fire(E event) {
        auto outgoing=current in transitions;
        if(outgoing is null)return false;
        auto target=event in *outgoing;
        if(target is null)return false;
        current=*target;
        return true;
    }
}
unittest {
    import std.exception : assertThrown;
    enum Status { draft, released, closed }
    enum Event { release, close }
    auto machine=new StateMachine!(Status,Event)(Status.draft);
    assert(machine.allow(Status.draft,Event.release,Status.released));
    assert(!machine.allow(Status.draft,Event.release,Status.closed));
    assert(machine.allow(Status.released,Event.close,Status.closed));
    assert(!machine.fire(Event.close)&&machine.state==Status.draft);
    assert(machine.canFire(Event.release)&&machine.fire(Event.release));
    assert(machine.state==Status.released);
    assert(machine.fire(Event.close)&&machine.state==Status.closed);
    assert(!machine.fire(Event.release));
    assertThrown(new StateMachine!(Status,Event)(cast(Status)99));
}
