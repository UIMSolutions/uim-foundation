// SPDX-License-Identifier: Apache-2.0
module uim.foundation.core.uuid;

import std.uuid : randomUUID;

/// Injectable identifier source. Identifiers are not authentication tokens.
interface IIdGenerator {
    string newId() @safe;
}

/// Generate a textual random UUID using Phobos.
class UuidGenerator : IIdGenerator {
    string newId() @safe {
        return randomUUID().toString();
    }
}

@safe unittest {
    import std.uuid : UUID;
    IIdGenerator generator = new UuidGenerator;
    auto id = generator.newId();
    assert(id.length == 36);
    assert(UUID(id).toString() == id);
}
