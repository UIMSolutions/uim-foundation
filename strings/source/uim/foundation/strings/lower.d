// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.strings.lower;

import std.algorithm : map;
import std.array : array;
import std.uni : toLower;

@safe:

/** 
  * Converts all characters in the given texts to lower case.
  *
  * Params:
  *   texts = The texts to convert to lower case.
  *
  * Returns:
  *   An array of texts converted to lower case.
  */
string[] lower(string[] texts) {
  return texts
    .map!(text => text.toLower)
    .array;
}
///
unittest {
  auto result = lower(["Hello World", "FOO bar", "MiXeD CaSe"]);
  assert(result.length == 3);
  assert(result[0] == "hello world");
  assert(result[1] == "foo bar");     
  assert(result[2] == "mixed case");
}

/** 
  * Converts all characters in the given text to lower case.
  *
  * Params:
  *   text = The text to convert to lower case.
  *
  * Returns:
  *   The text converted to lower case.
  */
string lower(string text) {
  return text.toLower;
}
///
unittest {
  assert(lower("Hello World") == "hello world");
  assert(lower("FOO bar") == "foo bar");
  assert(lower("MiXeD CaSe") == "mixed case");
}

/// Unicode and empty-input regression coverage.
unittest {
  assert(lower("ÄÖÜ") == "äöü");
  assert(lower("ÜBER") == "über");
  assert(lower("") == "");
  assert(lower(cast(string[]) null).length == 0);
  assert(lower(["Ä", "", "Ö"]) == ["ä", "", "ö"]);
}
