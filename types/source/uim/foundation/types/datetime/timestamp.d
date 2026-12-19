/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.types.datetime.timestamp;

import std.datetime : SysTime, UTC, Clock;
import std.exception : enforce;

/// Phobos SysTime stores 100-nanosecond ticks from 0001-01-01 UTC.
/// This offset separates its internal epoch from the Unix epoch.
enum long unixEpochStdTime = 621_355_968_000_000_000L;
private enum long ticksPerSecond = 10_000_000;
private enum long ticksPerMillisecond = 10_000;
private enum long nanosecondsPerTick = 100;

/// Convert a raw SysTime value to whole Unix units, truncating towards zero.
/// Splitting at the epoch avoids overflow for the full signed stdTime range.
private long wholeUnixUnits(long raw, long ticksPerUnit) pure nothrow @nogc @safe {
    if (raw >= long.min + unixEpochStdTime)
        return (raw - unixEpochStdTime) / ticksPerUnit;
    // Here raw is negative and epoch is exactly divisible by ticksPerUnit.
    return raw / ticksPerUnit - unixEpochStdTime / ticksPerUnit;
}

/// The epoch is exactly divisible by each supported unit. Check before
/// multiplying; shifting in units also avoids a spurious intermediate overflow.
private bool tryFromWholeUnits(long value, long ticksPerUnit, ref SysTime result) nothrow @safe {
    const shift = unixEpochStdTime / ticksPerUnit;
    if (value < long.min / ticksPerUnit - shift ||
        value > long.max / ticksPerUnit - shift)
        return false;
    result = SysTime((value + shift) * ticksPerUnit, UTC());
    return true;
}

/// Checked Unix seconds, independent of the host's local time zone.
bool tryFromUnixSeconds(long value, ref SysTime result) nothrow @safe {
    return tryFromWholeUnits(value, ticksPerSecond, result);
}

/// Checked Unix milliseconds; on failure the output remains unchanged.
bool tryFromUnixMilliseconds(long value, ref SysTime result) nothrow @safe {
    return tryFromWholeUnits(value, ticksPerMillisecond, result);
}

SysTime fromUnixMilliseconds(long value) @safe {
    SysTime result;
    enforce(tryFromUnixMilliseconds(value, result), "Unix millisecond timestamp out of range");
    return result;
}

/// Convert to Unix milliseconds, truncating fractional milliseconds towards zero.
long toUnixMilliseconds(SysTime value) pure nothrow @nogc @safe {
    return wholeUnixUnits(value.stdTime, ticksPerMillisecond);
}

/// Checked Unix 100-ns ticks (legacy uim unit); not the internal SysTime epoch.
bool tryFromUnixHectonanoseconds(long value, ref SysTime result) nothrow @safe {
    if (value > long.max - unixEpochStdTime) return false;
    result = SysTime(value + unixEpochStdTime, UTC());
    return true;
}

bool tryToUnixHectonanoseconds(SysTime value, ref long result) pure nothrow @nogc @safe {
    if (value.stdTime < long.min + unixEpochStdTime) return false;
    result = value.stdTime - unixEpochStdTime;
    return true;
}

/// Checked Unix nanoseconds. SysTime cannot represent fractions of 100 ns.
bool tryToUnixNanoseconds(SysTime value, ref long result) pure nothrow @nogc @safe {
    const raw = value.stdTime;
    if (raw < unixEpochStdTime + long.min / nanosecondsPerTick ||
        raw > unixEpochStdTime + long.max / nanosecondsPerTick)
        return false;
    result = (raw - unixEpochStdTime) * nanosecondsPerTick;
    return true;
}

long toUnixNanoseconds(SysTime value) @safe {
    long result;
    enforce(tryToUnixNanoseconds(value, result), "Unix nanosecond timestamp out of range");
    return result;
}

/// Truncates sub-100-ns residuals towards zero, including negative values.
SysTime fromUnixNanoseconds(long value) nothrow @safe {
    return SysTime(unixEpochStdTime + value / nanosecondsPerTick, UTC());
}

/// Current Unix time, rounded towards zero. No local calendar conversion.
long nowUnixMilliseconds() nothrow @nogc @safe {
    return wholeUnixUnits(Clock.currStdTime, ticksPerMillisecond);
}
long nowUnixSeconds() nothrow @nogc @safe {
    return wholeUnixUnits(Clock.currStdTime, ticksPerSecond);
}

unittest {
    import std.datetime : DateTime, LocalTime;
    import std.exception : assertThrown;
    auto epoch = SysTime(DateTime(1970, 1, 1), UTC());
    assert(epoch.stdTime == unixEpochStdTime);
    assert(fromUnixMilliseconds(0) == epoch);
    auto before = fromUnixMilliseconds(-1234);
    assert(toUnixMilliseconds(before) == -1234);
    assert(toUnixMilliseconds(SysTime(before.stdTime, LocalTime())) == -1234);
    assert(toUnixMilliseconds(SysTime(epoch.stdTime - 1, UTC())) == 0);
    assert(toUnixMilliseconds(SysTime(epoch.stdTime - 10001, UTC())) == -1);
    assert(toUnixNanoseconds(fromUnixNanoseconds(199)) == 100);
    assert(toUnixNanoseconds(fromUnixNanoseconds(-199)) == -100);
    assert(toUnixNanoseconds(fromUnixNanoseconds(long.min)) == long.min / 100 * 100);
    assert(toUnixNanoseconds(fromUnixNanoseconds(long.max)) == long.max / 100 * 100);
    long result = 42;
    assert(!tryToUnixNanoseconds(SysTime(long.max, UTC()), result) && result == 42);
    assert(!tryToUnixNanoseconds(SysTime(long.min, UTC()), result) && result == 42);
    assertThrown(toUnixNanoseconds(SysTime(long.max, UTC())));
    assert(tryToUnixHectonanoseconds(before, result) && result == -12_340_000);
    assert(!tryToUnixHectonanoseconds(SysTime(long.min, UTC()), result));
    auto restored = epoch;
    assert(tryFromUnixHectonanoseconds(result, restored) && restored == before);
    assert(!tryFromUnixHectonanoseconds(long.max, restored) && restored == before);
    assert(!tryFromUnixMilliseconds(long.max, restored) && restored == before);
    assert(!tryFromUnixMilliseconds(long.min, restored) && restored == before);
    assertThrown(fromUnixMilliseconds(long.max));
    assert(!tryFromUnixSeconds(long.max, restored) && restored == before);
    assert(tryFromUnixSeconds(-1, restored) && toUnixMilliseconds(restored) == -1000);

    // Check the full internal range without overflowing intermediate arithmetic.
    enum long lowerMs = long.min / 10_000 - unixEpochStdTime / 10_000;
    enum long upperMs = long.max / 10_000 - unixEpochStdTime / 10_000;
    assert(tryFromUnixMilliseconds(lowerMs, restored));
    assert(toUnixMilliseconds(restored) == lowerMs);
    assert(!tryFromUnixMilliseconds(lowerMs - 1, restored));
    assert(tryFromUnixMilliseconds(upperMs, restored));
    assert(toUnixMilliseconds(restored) == upperMs);
    assert(!tryFromUnixMilliseconds(upperMs + 1, restored));
    assert(toUnixMilliseconds(SysTime(long.min, UTC())) == lowerMs);
    assert(toUnixMilliseconds(SysTime(long.max, UTC())) == upperMs);
}
