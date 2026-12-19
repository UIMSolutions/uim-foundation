/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.types;

public: 
    import uim.foundation.types.datetime.systime : fromUnixSeconds, toUnixSeconds, toSystime, nowUTC, nowLocal, currentTime, toISO, fromISO, asUTC, epochTime, elapsed, addDuration, tryParseTime, parseTime;
    import uim.foundation.types.geographic.coordinate : GeoCoordinate, GeoCoordinateF, GeoCoordinateD;
    import uim.foundation.types.geographic.bounds : GeoBounds, GeoBoundsF, GeoBoundsD;
    import uim.foundation.types.geographic.circle : GeoCircle, GeoCircleF, GeoCircleD;
    import uim.foundation.types.colors.rgba : RGBAColor, RGBAfColor, RGBAdColor;
    import uim.foundation.types.colors.rgba8 : RGBA8Color;
    import uim.foundation.types.colors.hsva : HSVAColor, HSVAColorf, HSVAColord;

    import uim.foundation.types.numeric.decimal : FixedDecimal, Decimal, RoundingMode, DecimalException;
    import uim.foundation.types.numeric.range : NumericRange;

    import uim.foundation.types.units : Dimension, Unit, isUnit, Meter, Kilometer, Centimeter, Millimeter, Kilogram, Gram, Tonne, Second, Minute, Hour, Liter, Milliliter, CubicMeter, Piece, Quantity;

    import uim.foundation.types.identifiers.identifier : Identifier;
    import uim.foundation.types.numeric.percentage : Percentage;
    import uim.foundation.types.numeric.ratio : Ratio;
    import uim.foundation.types.numeric.tolerance : Tolerance;
    import uim.foundation.types.validation.values : NonEmptyString, Positive, NonNegative;
    import uim.foundation.types.images.raster : Raster;
    import uim.foundation.types.datetime.timestamp : unixEpochStdTime, tryFromUnixSeconds, tryFromUnixMilliseconds, fromUnixMilliseconds, toUnixMilliseconds, tryFromUnixHectonanoseconds, tryToUnixHectonanoseconds, tryToUnixNanoseconds, toUnixNanoseconds, fromUnixNanoseconds, nowUnixMilliseconds, nowUnixSeconds;
