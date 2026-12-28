// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.core.versioning;

/// Architecture baseline version, not a published release tag.
struct FoundationVersion {
    uint major;
    uint minor;
    uint patch;
}

enum foundationVersion = FoundationVersion(0, 1, 0);

@safe pure nothrow @nogc unittest {
    assert(foundationVersion.major == 0);
    assert(foundationVersion.minor == 1);
    assert(foundationVersion.patch == 0);
}
