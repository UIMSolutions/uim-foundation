// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.types.datetime.systime;
import std.datetime : SysTime, Clock, UTC, LocalTime;
import core.time : Duration, seconds;

SysTime fromUnixSeconds(long value) { return SysTime.fromUnixTime(value, UTC()); }
SysTime toSystime(long value) { return fromUnixSeconds(value); }
long toUnixSeconds(SysTime value) { return value.toUnixTime(); }
SysTime nowUTC() { return Clock.currTime(UTC()); }
SysTime nowLocal() { return Clock.currTime(LocalTime()); }
SysTime currentTime() { return nowLocal(); }
string toISO(SysTime value) { return value.toISOExtString(); }
SysTime fromISO(string value) { return SysTime.fromISOExtString(value); }
SysTime asUTC(SysTime value) { return value.toUTC(); }
SysTime epochTime() { return fromUnixSeconds(0); }
Duration elapsed(SysTime start, SysTime end) { return end - start; }
SysTime addDuration(SysTime value, Duration interval) { return value + interval; }
/// Leave output unchanged on invalid input.
bool tryParseTime(string value, ref SysTime result) {
    try { auto parsed = fromISO(value); result = parsed; return true; }
    catch (Exception) { return false; }
}
/// Legacy fallback; prefer tryParseTime to distinguish invalid input from epoch.
SysTime parseTime(string value) {
    auto result = epochTime();
    tryParseTime(value, result);
    return result;
}
unittest {
    auto epoch = epochTime();
    assert(toISO(epoch) == "1970-01-01T00:00:00Z");
    assert(toUnixSeconds(fromUnixSeconds(-1)) == -1);
    auto later = addDuration(epoch, seconds(5));
    assert(elapsed(epoch, later) == seconds(5));
    assert(fromISO(toISO(later)) == later);
    assert(!tryParseTime("invalid", later));
    assert(toUnixSeconds(later) == 5);
}
