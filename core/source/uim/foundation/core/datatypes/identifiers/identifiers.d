// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.datatypes.identifiers.identifiers;

// import uim.foundation.core.datatypes.identifiers.typed : StringId;

/// Identifier whose kind is part of its type. Empty is the default sentinel.
/// No format or domain validation is imposed by this primitive.
// struct Id(string kind) {
//     string value;

//     /// Explicit migration; an empty legacy value maps to unassigned.
//     /// Empty legacy tags cannot be represented by the new type.
//     static if (kind.length > 0) {
//         StringId!kind toTyped() const {
//             return isEmpty() ? StringId!kind.init : StringId!kind.fromValue(value);
//         }
//         static Id fromTyped(StringId!kind source) {
//             return Id(source.isAssigned ? source.value() : null);
//         }
//     }

//     bool isEmpty() const @safe pure nothrow @nogc {
//         return value.length == 0;
//     }

//     string toString() const @safe pure nothrow @nogc {
//         return value;
//     }
// }

// @safe unittest {
//     alias ServiceId = Id!"service";
//     alias TransferId = Id!"transfer";
//     static assert(!is(ServiceId == TransferId));
//     static assert(!is(ServiceId : TransferId));
//     assert(ServiceId.init.isEmpty());
//     auto id = ServiceId("service-123");
//     assert(!id.isEmpty());
//     assert(id.toString() == "service-123");
//     assert(id == ServiceId("service-123"));
// }

// unittest {
//     alias Old = Id!"Material";
//     auto old = Old("000123");
//     assert(old.toTyped().value == "000123");
//     assert(Old.fromTyped(old.toTyped()) == old);
//     assert(!Old.init.toTyped().isAssigned);
//     assert(Old.fromTyped(Old.init.toTyped()).isEmpty());
//     old.value = "000456";
//     assert(old.toTyped().value == "000456");
//     static assert(!__traits(compiles, Id!"".init.toTyped()));
//     static assert(!__traits(compiles, Old.fromTyped(StringId!"Other".init)));
// }
