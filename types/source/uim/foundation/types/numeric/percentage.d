// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.types.numeric.percentage;
import uim.foundation.types.numeric.decimal : FixedDecimal, RoundingMode;

/// Signed percentage points; 100 represents a factor of one.
/// Not restricted to [0,100]: domain-specific restrictions belong to consumers.
struct Percentage(uint Scale = 6) if (Scale <= 18) {
    alias Value = FixedDecimal!Scale;
    Value points;
    static Percentage parse(string text) { return Percentage(Value.parse(text)); }
    string toString() const { return points.toString() ~ "%"; }
    Value asFraction(RoundingMode mode) const { return points.multiplyRatio(1, 100, mode); }
}
unittest {
    auto rate = Percentage!6.parse("12.5");
    assert(rate.toString() == "12.500000%");
    assert(rate.asFraction(RoundingMode.halfEven).toString() == "0.125000");
    assert(Percentage!2.parse("-25").asFraction(RoundingMode.halfEven).raw == -25);
}
