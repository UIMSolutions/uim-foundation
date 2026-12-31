// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.strings.pascalize;

import std.algorithm : map;
import std.array : array, replace;
import std.string : capitalize;
import uim.foundation.strings.naming : NameStyle, tryFormatName;

@safe:

/**
  * Pascalizes the given array of texts by removing the specified delimiter and capitalizing the first letter of each word.
  *
  * Params:
  *   texts = An array of texts to pascalize.
  *   delimiter = The delimiter used to separate words in the input texts. Default is "_".
  *
  * Returns:
  *   An array of pascalized texts.
  */
string[] pascalize(string[] texts, string delimiter = "_") {
  return texts.map!(text => text.pascalize(delimiter)).array;
}
///
unittest {
  auto result = pascalize(["hello_world", "foo_bar"], "_");
  assert(result.length == 2);
  assert(result[0] == "HelloWorld");
  assert(result[1] == "FooBar");
}

/**
  * Pascalizes the given text by removing the specified delimiter and capitalizing the first letter of each word.
  *
  * Params:
  *   text = The text to pascalize.
  *   delimiter = The delimiter used to separate words in the input text. Default is "_".
  *
  * Returns:
  *   The pascalized text.
  */
string pascalize(string text, string delimiter = "_") {
  if (text.length == 0)
    return "";

  string normalized = text;
  if (delimiter.length != 0)
    normalized = replace(normalized, delimiter, " ");

  string formatted;
  if (tryFormatName(normalized, NameStyle.pascal, formatted))
    return formatted;

  return normalized.capitalize();
}
///
unittest {
  assert(pascalize("hello_world", "_") == "HelloWorld");
  assert(pascalize("foo-bar", "-") == "FooBar");
  assert(pascalize("multiple delimiters here", " ") == "MultipleDelimitersHere");
  assert(pascalize("purchase.order.id", ".") == "PurchaseOrderId");
  assert(pascalize("HTTPServer") == "HttpServer");
  assert(pascalize("IPv6Address") == "Ipv6Address");
}

