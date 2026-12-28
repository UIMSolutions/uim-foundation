// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.reflection.metadata;
import uim.foundation.reflection.members : fieldNames, fieldTypes;
import uim.foundation.reflection.attributes : hasUDA, getUDAValue;

/// Optional transport-neutral external field label.
struct FieldName { string name; }
/// Optional identity marker; no storage or validation semantics.
struct Identity {}
struct FieldMetadata {
    string name;
    string externalName;
    string typeName;
    bool identity;
}
/// Compile-time description of struct instance fields, in declaration order.
/// typeName is a compiler display string, not a wire schema identifier.
FieldMetadata[] describeFields(T)() if (is(T == struct)) {
    FieldMetadata[] result;
    static foreach (i, name; fieldNames!T) {{
        alias member = __traits(getMember, T, name);
        alias Field = fieldTypes!T[i];
        result ~= FieldMetadata(name,
            getUDAValue!(member, FieldName, name),
            Field.stringof,
            hasUDA!(member, Identity));
    }}
    return result;
}
unittest {
    struct Product {
        @Identity @FieldName("product_id") int id;
        string name;
    }
    enum fields = describeFields!Product();
    static assert(fields.length == 2);
    static assert(fields[0].identity);
    static assert(fields[0].externalName == "product_id");
    static assert(fields[1].externalName == "name");
    static assert(!fields[1].identity);
}
