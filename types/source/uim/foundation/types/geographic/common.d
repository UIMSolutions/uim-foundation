// SPDX-License-Identifier: Apache-2.0
// Derived from UIM Framework; see migration manifest.
// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.types.geographic.common;

import std.math : PI;
import std.traits : isFloatingPoint;

@safe:

enum double degToRad = PI / 180.0;
enum double radToDeg = 180.0 / PI;

/// WGS84 mean Earth radius in meters.
enum double earthRadiusMeters = 6_371_008.8;

enum bool isGeoFloat(T) = isFloatingPoint!T;


