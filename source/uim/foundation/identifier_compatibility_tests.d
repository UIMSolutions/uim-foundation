// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 Ozan NUrettin Süel
module uim.foundation.identifier_compatibility_tests;

// Check public entry points from a consumer outside the core and types modules.
unittest {
    import coreApi = uim.foundation.core;
    import rootApi = uim.foundation;
    import textLegacy = uim.foundation.core.identifiers;
    import textRelocated = uim.foundation.core.datatypes.identifiers.identifiers;
    import typedLegacy = uim.foundation.core.typedidentifier;
    import typedCanonical = uim.foundation.core.datatypes.identifiers.typed;
    import generatorLegacy = uim.foundation.core.identifiergenerators;
    import generatorCanonical = uim.foundation.core.datatypes.identifiers.generators;
    import uuidLegacy = uim.foundation.core.uuid;
    import uuidCanonical = uim.foundation.core.datatypes.uuids.uuid;
    import typesApi = uim.foundation.types;
    import identifierLegacy = uim.foundation.types.identifiers.identifier;
    import identifierCanonical = uim.foundation.core.datatypes.identifiers.identifier;

    static assert(is(rootApi.Id!"Material" == coreApi.Id!"Material"));
    static assert(is(textLegacy.Id!"Material" == textRelocated.Id!"Material"));
    static assert(is(coreApi.Id!"Material" == textLegacy.Id!"Material"));
    static assert(is(typedLegacy.StringId!"Material" == typedCanonical.StringId!"Material"));
    static assert(is(coreApi.IntId!"Record" == typedCanonical.IntId!"Record"));
    static assert(is(coreApi.LongId!"Record" == typedCanonical.LongId!"Record"));
    static assert(is(coreApi.ULongId!"Record" == typedCanonical.ULongId!"Record"));
    static assert(is(coreApi.UuidId!"Record" == typedCanonical.UuidId!"Record"));
    static assert(is(coreApi.StringId!"Material" == typedCanonical.TypedIdentifier!("Material", string)));
    static assert(is(generatorLegacy.SequenceGenerator!("Record", long) ==
        generatorCanonical.SequenceGenerator!("Record", long)));
    static assert(is(coreApi.IIdentifierGenerator!("Record", long) ==
        generatorCanonical.IIdentifierGenerator!("Record", long)));
    static assert(is(uuidLegacy.IIdGenerator == uuidCanonical.IIdGenerator));
    static assert(is(rootApi.UuidGenerator == uuidCanonical.UuidGenerator));
    static assert(is(typesApi.Identifier!"Event" == identifierCanonical.Identifier!"Event"));
    static assert(is(identifierLegacy.Identifier!"Event" == typesApi.Identifier!"Event"));

    alias Material = rootApi.Id!"Material";
    auto material = Material("000123");
    material.value = "000456";
    assert(material.toTyped().value() == "000456");
    assert(Material.fromTyped(material.toTyped()) == material);
    assert(!Material.init.toTyped().isAssigned);

    coreApi.IIdentifierGenerator!("Record", long) sequence =
        new generatorLegacy.SequenceGenerator!("Record", long)(0);
    auto zero = sequence.newId();
    assert(zero.isAssigned && zero.value() == 0);
    assert(zero != coreApi.LongId!"Record".init);
    assert(sequence.newId().value() == 1);

    alias Event = typesApi.Identifier!"Event";
    auto event = Event.parse("12345678-1234-1234-1234-123456789abc");
    auto restored = Event.fromTyped(event.toTyped());
    assert(restored == event);
    assert(!Event.fromTyped(Event.init.toTyped()).isAssigned);
}
