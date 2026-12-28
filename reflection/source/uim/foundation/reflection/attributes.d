// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.reflection.attributes;
import std.traits : getUDAs;
import std.meta : AliasSeq;

/// Attribute values matching a type, in compiler-provided declaration order.
template attributesOf(alias symbol, UDA) {
    static if (__traits(compiles, getUDAs!(symbol, UDA)))
        alias attributesOf = getUDAs!(symbol, UDA);
    else
        alias attributesOf = AliasSeq!();
}
enum hasUDA(alias symbol, UDA) = attributesOf!(symbol, UDA).length != 0;

/// Compatibility helper: first UDA's nonempty compile-time string name, otherwise fallback.
template getUDAValue(alias symbol, UDA, string fallbackName) {
    static if (hasUDA!(symbol, UDA)) {
        alias firstUDA = attributesOf!(symbol, UDA)[0];
        static if (__traits(compiles, { enum string name = firstUDA.name; })) {
            enum string getUDAValue = firstUDA.name.length ? firstUDA.name : fallbackName;
        } else {
            enum string getUDAValue = fallbackName;
        }
    } else {
        enum string getUDAValue = fallbackName;
    }
}
unittest {
    struct Name { string name; }
    struct Marker {}
    struct Sample {
        @Name("external") int value;
        @Name("") int emptyName;
        @Marker int marked;
        int plain;
    }
    static assert(hasUDA!(Sample.value, Name));
    static assert(!hasUDA!(Sample.plain, Name));
    static assert(getUDAValue!(Sample.value, Name, "fallback") == "external");
    static assert(getUDAValue!(Sample.emptyName, Name, "fallback") == "fallback");
    static assert(getUDAValue!(Sample.marked, Marker, "fallback") == "fallback");
    static assert(getUDAValue!(Sample.plain, Name, "fallback") == "fallback");
}
