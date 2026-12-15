// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.identifiers;

/// Identifier whose kind is part of its type. Empty is the default sentinel.
/// No format or domain validation is imposed by this primitive.
struct Id(string kind) {
    string value;

    bool isEmpty() const @safe pure nothrow @nogc {
        return value.length == 0;
    }

    string toString() const @safe pure nothrow @nogc {
        return value;
    }
}

@safe unittest {
    alias ServiceId = Id!"service";
    alias TransferId = Id!"transfer";
    static assert(!is(ServiceId == TransferId));
    static assert(!is(ServiceId : TransferId));
    assert(ServiceId.init.isEmpty());
    auto id = ServiceId("service-123");
    assert(!id.isEmpty());
    assert(id.toString() == "service-123");
    assert(id == ServiceId("service-123"));
}
