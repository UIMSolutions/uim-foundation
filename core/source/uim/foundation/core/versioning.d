/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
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
