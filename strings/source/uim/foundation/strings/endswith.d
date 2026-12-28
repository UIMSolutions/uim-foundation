// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.strings.endswith;

import std.algorithm : all, any, endsWith;

@safe:

/**
  Checks if all strings in the array end with the specified text.
  
  Empty arrays and empty search text return false.

  Params:
      values = The array of strings to check.
      text = The text to check for at the end of each string.
  
  Returns:
      true if all strings end with the specified text, false otherwise.
  */
bool allEndsWith(string[] values, string text) {
  if (text.length == 0 || values.length == 0) {
    return false;
  }

  return values.all!(value => endsWith(value, text));
}
///
unittest {
  auto testValues = ["filename.txt", "document.txt", "image.png"];

  assert(allEndsWith(testValues[0 .. 2], ".txt") == true);
  assert(allEndsWith(testValues, ".txt") == false);
}

/**
  Checks if any string in the array ends with the specified text.
  
  Empty arrays and empty search text return false.

  Params:
      values = The array of strings to check.
      text = The text to check for at the end of each string.
  
  Returns:
      true if any string ends with the specified text, false otherwise.
  */
bool anyEndsWith(string[] values, string text) {
  if (text.length == 0 || values.length == 0) {
    return false;
  }

  return values.any!(value => endsWith(value, text));
}
///
unittest {
  auto testValues = ["filename.txt", "document.txt", "image.png"];

  assert(anyEndsWith(testValues, ".png") == true);
  assert(anyEndsWith(testValues, ".pdf") == false);
}

/// Preserve the existing empty-input and case-sensitive contract.
unittest {
  assert(!allEndsWith(null, "a"));
  assert(!anyEndsWith(null, "a"));
  assert(!allEndsWith(["a"], ""));
  assert(!anyEndsWith(["a"], ""));
  assert(!allEndsWith(["a", "b"], "a"));
  assert(anyEndsWith(["a", "b"], "a"));
  assert(!anyEndsWith(["A"], "a"));
  assert(allEndsWith(["ä", "ä"], "ä"));
}
