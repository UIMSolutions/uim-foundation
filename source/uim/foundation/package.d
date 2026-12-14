/// Public convenience entry point.
module uim.foundation;

public import uim.foundation.core : FoundationVersion, foundationVersion, IClock, SystemClock, FixedClock;

unittest {
    assert(foundationVersion == FoundationVersion(0, 1, 0));
}
