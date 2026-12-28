// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.json.conversion;
import std.json : JSONValue;
import std.exception : enforce;
import uim.foundation.json.value : requireString, requireMember;
import uim.foundation.types.numeric.decimal : FixedDecimal;
import uim.foundation.core.datatypes.identifiers.identifier : Identifier;
import uim.foundation.types.units.quantity : Quantity;
import uim.foundation.errors.error : ErrorInfo, ErrorCode, ErrorCategory, Severity;

/// Decimal strings preserve every coefficient digit and fixed scale.
JSONValue encodeDecimal(uint Scale)(FixedDecimal!Scale value) {
    return JSONValue(value.toString());
}
FixedDecimal!Scale decodeDecimal(uint Scale)(JSONValue value) {
    return FixedDecimal!Scale.parse(requireString(value));
}
JSONValue encodeIdentifier(string Tag)(Identifier!Tag value) {
    return JSONValue(value.toString());
}
Identifier!Tag decodeIdentifier(string Tag)(JSONValue value) {
    return Identifier!Tag.parse(requireString(value));
}
JSONValue encodeQuantity(U,uint Scale)(Quantity!(U,Scale) value) {
    return JSONValue(["value":encodeDecimal(value.value), "unit":JSONValue(U.symbol)]);
}
Quantity!(U,Scale) decodeQuantity(U,uint Scale=6)(JSONValue value) {
    enforce(requireString(requireMember(value,"unit"))==U.symbol, "Quantity unit mismatch");
    return Quantity!(U,Scale)(decodeDecimal!Scale(requireMember(value,"value")));
}
/// Explicit public payload: only code, producer-selected message, category, severity.
/// Caller must approve message disclosure. Never serializes diagnostics or exception traces.
JSONValue encodeError(ErrorInfo value) {
    import std.conv : to;
    enforce(value.isAssigned(), "Unassigned error");
    return JSONValue(["code":JSONValue(value.code.value),
        "message":JSONValue(value.message),
        "category":JSONValue(value.category.to!string),
        "severity":JSONValue(value.severity.to!string)]);
}
unittest {
    import std.exception : assertThrown;
    import uim.foundation.types.units.unit : Meter, Kilometer;
    alias D=FixedDecimal!6;
    auto decimal=D.fromRaw(long.max);
    assert(decodeDecimal!6(encodeDecimal(decimal)).raw==long.max);
    assert(decodeDecimal!6(encodeDecimal(D.fromRaw(long.min))).raw==long.min);
    assertThrown(decodeDecimal!6(JSONValue(1.25)));
    auto id=Identifier!"Product".parse("12345678-1234-1234-1234-123456789abc");
    assert(decodeIdentifier!"Product"(encodeIdentifier(id)).toString()==id.toString());
    auto quantity=Quantity!Meter.parse("1500");
    auto encoded=encodeQuantity(quantity);
    assert(decodeQuantity!Meter(encoded).value.raw==quantity.value.raw);
    assertThrown(decodeQuantity!Kilometer(encoded));
    auto error=encodeError(ErrorInfo(ErrorCode("product.missing"),"Not found",ErrorCategory.notFound));
    assert(error["code"].str=="product.missing");
    assert(error.object.length==4);
}
