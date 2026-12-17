// SPDX-License-Identifier: Apache-2.0
// Derived from UIMSolutions/uim-framework; see migration manifest.
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.foundation.core.datatypes.booleans.toggle;

import std.algorithm : map;
import std.array : array;

@safe:

/**
  * Toggles a single boolean value.
  *
  * Params:
  *   value = The boolean value to toggle.
  *
  * Returns:
  *   The toggled boolean value.
**/
bool toggle(bool value) {
  return !value;
}
///
unittest {
  assert(toggle(true) == false);
  assert(toggle(false) == true);
}

/**
  * Toggles each boolean value in the given array.
  *
  * Params:
  *   values = An array of boolean values to toggle.
  *
  * Returns:
  *   A new array with each boolean value toggled.
**/
bool[] toggle(bool[] values) {
  return values.map!toggle.array;
}
///
unittest {
  assert(toggle(true) == false);
  assert(toggle(false) == true);

  auto boolArray = [true, false, true, true, false];
  auto toggledArray = boolArray.toggle();
  assert(toggledArray.length == boolArray.length);
  assert(toggledArray[0] == false);
  assert(toggledArray[1] == true);
  assert(toggledArray[2] == false);
  assert(toggledArray[3] == false);
  assert(toggledArray[4] == true);
}

