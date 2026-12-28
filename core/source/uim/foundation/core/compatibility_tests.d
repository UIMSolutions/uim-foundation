// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.core.compatibility_tests;

unittest {
    import uim.foundation.core;
    import std.uuid : UUID;
    enum canonical = "12345678-1234-1234-1234-123456789abc";
    foreach(text;[canonical,"",NULLID," " ~ canonical,canonical ~ " ","invalid",
        "12345678_1234-1234-1234-123456789abc"]){
        assert(isUUID(text,false)==isUuidText(text));
    }
    assert(isUUID(" "~canonical));
    assert(!isUuidText(" "~canonical));
    auto id=UUID(canonical);
    assert(toStringCompact(id)==compactUuid(id));
    assert(toStringCompact([id,NULLUUID])==[compactUuid(id),compactUuid(NULLUUID)]);
    assert(isNullUUID(NULLUUID)&&isNilUuid(NULLUUID)&&isNull(NULLUUID));
    assert(!isNullUUID(id)&&!isNilUuid(id));
    UUID parsed=id;
    assert(!tryParseUUID("invalid",parsed)&&parsed==id);
    assert(tryParseUUID(" "~NULLID~" ",parsed)&&isNilUuid(parsed));

    // These enum APIs intentionally have different policies.
    enum Status { pending, ready, final_ }
    Status status=Status.ready;
    assert(!tryParseEnum("missing",status)&&status==Status.ready);
    assert(!tryParseEnumName("missing",status)&&status==Status.init);
    assert(tryParseEnumName(" READY ",status)&&status==Status.ready);
    assert(!tryParseEnum(" READY ",status));
    assert(parseEnum("final",Status.pending)==Status.final_);
    assert(parseEnumName("final",Status.pending)==Status.pending);
    enum Wire : string { ready="R", stopped="S" }
    Wire wire;
    assert(tryParseEnumWire("R",wire)&&wire==Wire.ready);
    assert(!tryParseEnumWire("r",wire));
    assert(tryParseEnum("r",wire)&&wire==Wire.ready);
}
