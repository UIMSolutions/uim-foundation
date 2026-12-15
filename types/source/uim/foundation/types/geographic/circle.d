// SPDX-License-Identifier: Apache-2.0
// Derived from UIM Framework; see migration manifest.
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.types.geographic.circle;

import std.math : isFinite;
import uim.foundation.types.geographic.common : isGeoFloat, earthRadiusMeters;
import uim.foundation.types.geographic.coordinate : GeoCoordinate;

@safe:

struct GeoCircle(T = double) if (isGeoFloat!T) {
	GeoCoordinate!T center;
	double radiusMeters;

	bool isValid() const pure nothrow {
		return center.isValid() && isFinite(radiusMeters) && radiusMeters >= 0.0;
	}

	bool contains(const GeoCoordinate!T point, double radius = earthRadiusMeters) const pure {
		if (!isValid() || !point.isValid() || !isFinite(radius) || radius <= 0) {
			return false;
		}
		return center.distanceTo(point, radius) <= radiusMeters;
	}
}

alias GeoCircleF = GeoCircle!float;
alias GeoCircleD = GeoCircle!double;

