// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.strings.startswith;

import std.algorithm : all, any, startsWith;

@safe:

/**
  Checks if all strings in the array start with the specified text.
  
  Empty arrays and empty search text return false.

  Params:
    values = The array of strings to check.
    text = The text to check for at the start of each string.
  
  Returns:
      True if all strings start with the specified text, false otherwise.
  */
bool allStartsWith(string[] values, string text) {
  if (text.length == 0 || values.length == 0) {
    return false;
  }

  return values.all!(value => startsWith(value, text));
}
///
unittest {
  auto testValues = ["apple_pie", "apple_crisp", "apple_sauce"];

  assert(allStartsWith(testValues[0 .. 2], "apple") == true);
  assert(allStartsWith(testValues, "apple") == true);
}

/**
  Checks if any string in the array starts with the specified text.
  
  Empty arrays and empty search text return false.

  Params:
    values = The array of strings to check.
    text = The text to check for at the start of each string.
  
  Returns:
      True if any string starts with the specified text, false otherwise.
  */
bool anyStartsWith(string[] values, string text) {
  if (text.length == 0 || values.length == 0) {
    return false;
  }

  return values.any!(value => startsWith(value, text));
}
///
unittest {
  auto testValues = ["apple_pie", "apple_crisp", "apple_sauce"];

  assert(anyStartsWith(testValues, "apple") == true);
  assert(anyStartsWith(testValues, "banana") == false);
}


/// Preserve the existing empty-input and case-sensitive contract.
unittest {
  assert(!allStartsWith(null, "a"));
  assert(!anyStartsWith(null, "a"));
  assert(!allStartsWith(["a"], ""));
  assert(!anyStartsWith(["a"], ""));
  assert(!allStartsWith(["a", "b"], "a"));
  assert(anyStartsWith(["a", "b"], "a"));
  assert(!anyStartsWith(["A"], "a"));
  assert(allStartsWith(["ä", "ä"], "ä"));
}
