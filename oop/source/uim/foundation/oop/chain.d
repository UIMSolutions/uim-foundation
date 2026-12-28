// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.oop.chain;
import std.exception : enforce;

/// First handler returning true wins; false means not handled.
/// A declining handler cannot overwrite the caller's output slot.
final class HandlerChain(Input, Output) {
    alias Handler = bool delegate(Input, ref Output);
    private Handler[] handlers;
    void add(Handler handler) {
        enforce(handler !is null, "Handler required");
        handlers ~= handler;
    }
    bool tryHandle(Input input, ref Output output) {
        auto snapshot = handlers.dup;
        foreach (handler; snapshot) {
            Output candidate;
            if (handler(input,candidate)) { output=candidate; return true; }
        }
        return false;
    }
    size_t count() const { return handlers.length; }
}
unittest {
    auto chain = new HandlerChain!(int,string);
    int calls;
    chain.add((int x, ref string outValue) { ++calls; outValue="discard"; return false; });
    chain.add((int x, ref string outValue) { ++calls; if(x!=1)return false; outValue="handled"; return true; });
    chain.add((int x, ref string outValue) { ++calls; return false; });
    string output="original";
    assert(chain.tryHandle(1,output) && output=="handled" && calls==2);
    output="original";
    assert(!chain.tryHandle(2,output) && output=="original" && calls==5);
}
