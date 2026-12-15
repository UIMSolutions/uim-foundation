/// Checked portable numerical operations.
module uim.foundation.numerics;
public import uim.foundation.numerics.ranges : tryNormalize, tryMapRange;
public import uim.foundation.numerics.fuzzy : isMembership, tryComplement,
    tryTriangularMembership, tryTrapezoidalMembership;

public import uim.foundation.numerics.tolerance : validTolerance, approximatelyEqual;
