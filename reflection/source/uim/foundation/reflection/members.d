// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.reflection.members;
import std.traits : FieldNameTuple, Fields, Unqual;
import uim.foundation.reflection.attributes : hasUDA;

/// Struct instance fields in declaration order. Excludes methods/static members.
alias fieldNames(T) = FieldNameTuple!(Unqual!T);
alias fieldTypes(T) = Fields!(Unqual!T);

template fieldCount(T) if (is(T == struct)) {
    enum fieldCount = fieldNames!T.length;
}

/// Compile-time names of struct fields carrying the specified UDA.
string[] fieldsWithUDA(T, UDA)() if (is(T == struct)) {
    string[] result;
    static foreach (name; fieldNames!T) {
        static if (hasUDA!(__traits(getMember, T, name), UDA))
            result ~= name;
    }
    return result;
}
unittest {
    struct Key {}
    struct Product {
        @Key int id;
        string name;
        static int counter;
        int method() { return id; }
    }
    static assert(fieldCount!Product == 2);
    static assert(fieldNames!Product[0] == "id");
    static assert(is(fieldTypes!Product[1] == string));
    static assert(fieldsWithUDA!(Product, Key)() == ["id"]);
}
