/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.types.regression_tests;

import uim.foundation.types;
import std.math : abs;
import std.exception : assertThrown;

unittest {
    auto origin = GeoCoordinateD(0,0,0);
    auto east = GeoCoordinateD(0,1,0);
    assert(abs(origin.distanceTo(east)-111195) < 2);
    assert(abs(origin.initialBearingTo(east)-90) < 1e-8);
    assert(abs(origin.moved(111195,90).longitude-1) < 0.001);
    auto bounds = GeoBoundsD(-10,170,10,-170);
    assert(bounds.contains(GeoCoordinateD(0,179,0)));
    assert(!bounds.contains(origin));
    assert(GeoCircleD(origin, 120000).contains(east));
    assertThrown(origin.distanceTo(east,0));
    assert(!GeoCircleD(origin,double.infinity).isValid());
}
unittest {
    auto color = RGBA8Color.fromHex("#F80C");
    assert(color.toHexRGBA == "#FF8800CC");
    assert(color.toFloat.to8Bit == color);
    assert(RGBA8Color.fromHex("#123456").toHexRGB == "#123456");
    assertThrown(RGBA8Color.fromHex("#XYZ"));
    auto normalized = HSVAColorf(float.infinity,1,1).normalized;
    assert(normalized.h == 0 && normalized.isValid);
    auto red = HSVAColorf(0,1,1).toRGBA;
    assert(red.r == 1 && red.g == 0 && red.b == 0);
    assert(RGBAfColor(float.nan,0,0).clamped.r == 0);
}
