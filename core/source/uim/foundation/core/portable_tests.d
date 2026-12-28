// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.core.portable_tests;
import uim.foundation.core : SORTORDERS, NOSORT, ASC, DESC, toggle, translateTo, allStartsWith, anyStartsWith, allEndsWith, anyEndsWith;
unittest {
    assert(NOSORT == SORTORDERS.NONE);
    assert(ASC == SORTORDERS.ASCENDING);
    assert(DESC == SORTORDERS.DESCENDING);
    bool[] empty;
    assert(toggle(empty).length == 0);
    auto input = [true, false];
    assert(toggle(toggle(input)) == input);
    assert(input == [true, false]);
    assert(translateTo(false, 10, 20) == 20);
    string[] none;
    assert(!allStartsWith(none, "a"));
    assert(!anyStartsWith(["a"], ""));
    assert(!allEndsWith(["a"], ""));
    assert(!anyEndsWith(none, "a"));
    assert(allStartsWith(["alpha", "alpine"], "al"));
    assert(anyEndsWith(["alpha", "beta"], "ta"));
}
