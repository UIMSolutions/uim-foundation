// SPDX-License-Identifier: Apache-2.0
// Derived from UIM Framework; see migration manifest.
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.types.geographic.common;

import std.math : PI;
import std.traits : isFloatingPoint;

@safe:

enum double degToRad = PI / 180.0;
enum double radToDeg = 180.0 / PI;

/// WGS84 mean Earth radius in meters.
enum double earthRadiusMeters = 6_371_008.8;

enum bool isGeoFloat(T) = isFloatingPoint!T;


