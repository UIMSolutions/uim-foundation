// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.clock;

import std.datetime.systime : SysTime, Clock;
import std.datetime.timezone : UTC;

/// Wall-clock time source. Not a monotonic timer.
interface IClock {
    SysTime now() @safe;
}

/// UTC wall-clock time from the operating system.
final class SystemClock : IClock {
    SysTime now() @safe {
        return Clock.currTime(UTC());
    }
}

/// Deterministic wall clock for tests and simulations.
final class FixedClock : IClock {
    private SysTime value;

    this(SysTime initial) @safe {
        value = initial;
    }

    SysTime now() @safe {
        return value;
    }

    void setTime(SysTime next) @safe {
        value = next;
    }
}

@safe unittest {
    import std.datetime : DateTime;
    auto first = SysTime(DateTime(2026, 1, 1), UTC());
    auto second = SysTime(DateTime(2026, 1, 2), UTC());
    auto fixedClock = new FixedClock(first);
    IClock clock = fixedClock;
    assert(clock.now() == first);
    fixedClock.setTime(second);
    assert(clock.now() == second);
}
