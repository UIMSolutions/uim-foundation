// SPDX-License-Identifier: Apache-2.0
module app;

import uim.foundation.numerics : tryAdaptiveSimpson, tryRomberg;
import uim.foundation.core.datatypes.identifiers.typed : StringId, LongId, UuidId, TypedIdentifier;
import std.math : isNaN;

void main() @safe {
    double result;
    double delegate(double) @safe pure f = (double x) @safe pure => x*x*x*x;
    assert(tryAdaptiveSimpson(f, 0, 1, 1e-10, 20, 2000, result));
    assert(result > 0.19999999 && result < 0.20000001);
    assert(tryRomberg(f, 1, 0, 1e-10, 8, 257, result));
    assert(result < -0.19999999 && result > -0.20000001);
    assert(!tryAdaptiveSimpson(f, 0, 1, 1e-10, 20, 5, result) && isNaN(result));

    assert(StringId!"Material".fromValue("000123").value == "000123");
    assert(LongId!"Row".fromValue(0).isAssigned && !LongId!"Row".init.isAssigned);
    assert(UuidId!"Event".parse("12345678-1234-1234-1234-123456789abc").isAssigned);
    struct Key { enum isIdentifierKey = true; string tenant; long row; }
    alias Row = TypedIdentifier!("TenantRow", Key);
    assert(Row.fromValue(Key("a",0)) != Row.fromValue(Key("b",0)));
}
