// SPDX-License-Identifier: Apache-2.0
// Derived from UIM Framework; see migration manifest.
// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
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

