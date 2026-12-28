// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.identifier_compatibility_tests;

// Check public entry points from a consumer outside the core and types modules.
unittest {
    import coreApi = uim.foundation.core;
    import rootApi = uim.foundation;
    import typedId = uim.foundation.core.identifiers;
    import textRelocated = uim.foundation.core.identifiers;
    import typedCanonical = uim.foundation.core.datatypes.identifiers.typed;
    import generators = uim.foundation.core.datatypes.identifiers.generators;    
    import uuidCanonical = uim.foundation.core.datatypes.uuids.uuid;
    import typesApi = uim.foundation.types;
    import identifierCanonical = uim.foundation.core.datatypes.identifiers.identifier;

    alias Material = rootApi.Id!"Material";
    auto material = Material("000123");
    material.value = "000456";
    assert(material.toTyped().value() == "000456");
    assert(Material.fromTyped(material.toTyped()) == material);
    assert(!Material.init.toTyped().isAssigned);

    coreApi.IIdentifierGenerator!("Record", long) sequence =
        new generators.SequenceGenerator!("Record", long)(0);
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
