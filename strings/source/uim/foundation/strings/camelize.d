// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.strings.camelize;

import std.algorithm : map;
import std.array : array, replace;
import std.uni : toLower;
import std.string : capitalize;
import uim.foundation.strings.naming : NameStyle, tryFormatName;

@safe:

/**
  * Camelizes the given array of texts by removing the specified delimiter and capitalizing the first letter of each word.
  *
  * Params:
  *   texts = An array of texts to camelize.
  *   delimiter = The delimiter used to separate words in the input texts. Default is "_".
  *
  * Returns:
  *   An array of camelized texts.
  */
string[] camelize(string[] texts, string delimiter = "_") {
  return texts.map!(text => text.camelize(delimiter)).array;
}
///
unittest {
  auto result = camelize(["hello_world", "foo_bar"], "_");
  assert(result.length == 2);
  assert(result[0] == "helloWorld");
  assert(result[1] == "fooBar");
}

/**
  * Camelizes the given text by removing the specified delimiter and capitalizing the first letter of each word.
  *
  * Params:
  *   text = The text to camelize.
  *   delimiter = The delimiter used to separate words in the input text. Default is "_".
  *
  * Returns:
  *   The camelized text.
  */
string camelize(string text, string delimiter = "_") {
  if (text.length == 0)
    return "";

  string normalized = text;
  if (delimiter.length != 0)
    normalized = replace(normalized, delimiter, " ");

  string formatted;
  if (tryFormatName(normalized, NameStyle.camel, formatted))
    return formatted;

  // Preserve Unicode support for names outside the ASCII technical-name format.
  if (normalized.length == 0)
    return "";
  return normalized.toLower().capitalize();
}
///
unittest {
  assert(camelize("hello_world", "_") == "helloWorld");
  assert(camelize("foo-bar", "-") == "fooBar");
  assert(camelize("multiple delimiters here", " ") == "multipleDelimitersHere");
  assert(camelize("purchase.order.id", ".") == "purchaseOrderId");
  assert(camelize("HTTPServer") == "httpServer");
  assert(camelize("IPv6Address") == "ipv6Address");
}

