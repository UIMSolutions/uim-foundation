// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2025 Ozan Nurettin Süel (aka UIManufaktur)                                                  *
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.         *
* Authors: Ozan Nurettin Süel (aka UIManufaktur)                                                                *
*****************************************************************************************************************/
module uim.foundation.json.versions;

import std.json : JSONValue, JSONType;
import uim.foundation.json.value : tryMember;
import uim.foundation.json.patch : jsonEqual;

/// All explicitly selected top-level members must exist and compare equal.
/// Both arguments must be objects and the selector must be nonempty.
/// Nested values use the existing logical JSON equality, not recursive subset
/// matching. Explicit null differs from a missing member.
bool matchesDocumentFields(JSONValue document, JSONValue selector) {
    if (document.type != JSONType.object ||
        selector.type != JSONType.object || selector.object.length == 0)
        return false;
    foreach (key, expected; selector.object) {
        JSONValue actual;
        if (!tryMember(document, key, actual) || !jsonEqual(actual, expected))
            return false;
    }
    return true;
}

private bool isWireId(JSONValue id) {
    return id.type == JSONType.integer || id.type == JSONType.uinteger ||
        (id.type == JSONType.string && id.str.length != 0);
}

private bool tryRevision(JSONValue value, ref ulong revision) {
    if (value.type == JSONType.uinteger) {
        revision = value.uinteger;
        return true;
    }
    if (value.type == JSONType.integer && value.integer >= 0) {
        revision = cast(ulong)value.integer;
        return true;
    }
    return false;
}

/// Choose the highest versionNumber belonging to the exact supplied wire ID.
/// IDs are nonempty strings (including UUID text) or signed/unsigned integers;
/// numerical zero is valid, and text is never converted to a number.
/// Revision numbers are nonnegative integers; zero is a real revision.
/// Non-object records, missing/invalid IDs and unrelated IDs are ignored.
/// A malformed revision for a matching ID, no match, or duplicate highest
/// revision returns false and leaves result untouched. The result shares JSON
/// storage with the input; use cloneDocument if independent ownership is needed.
/// No file-system, persistence, or tenant/security policy is implied.
bool tryLatestDocumentVersion(JSONValue[] documents, JSONValue id, ref JSONValue result) {
    if (!isWireId(id)) return false;
    bool found, ambiguous;
    ulong highest;
    JSONValue latest;
    foreach (document; documents) {
        JSONValue candidateId, version_;
        if (!tryMember(document, "id", candidateId) ||
            !isWireId(candidateId) || !jsonEqual(candidateId, id))
            continue;
        ulong revision;
        if (!tryMember(document, "versionNumber", version_) ||
            !tryRevision(version_, revision))
            return false;
        if (!found || revision > highest) {
            found = true;
            highest = revision;
            latest = document;
            ambiguous = false;
        } else if (revision == highest) {
            ambiguous = true;
        }
    }
    if (!found || ambiguous) return false;
    result = latest;
    return true;
}

unittest {
    import std.json : parseJSON;
    auto doc = parseJSON(`{"id":"0001","count":1,"null":null,"nested":{"a":1,"b":2}}`);
    assert(matchesDocumentFields(doc, parseJSON(`{"id":"0001","null":null}`)));
    assert(matchesDocumentFields(doc, parseJSON(`{"count":1.0}`)));
    assert(matchesDocumentFields(doc, parseJSON(`{"nested":{"b":2,"a":1}}`)));
    assert(!matchesDocumentFields(doc, parseJSON(`{"nested":{"a":1}}`)));
    assert(!matchesDocumentFields(doc, parseJSON(`{"id":1}`)));
    assert(!matchesDocumentFields(doc, parseJSON(`{"missing":null}`)));
    assert(!matchesDocumentFields(doc, parseJSON(`{}`)));
    assert(!matchesDocumentFields(doc, parseJSON(`[]`)));
    assert(!matchesDocumentFields(JSONValue(1), doc));
}

unittest {
    import std.json : parseJSON;
    auto documents = parseJSON(`[
        {"id":"001","versionNumber":2},
        {"id":1,"versionNumber":99},
        {"id":"001","versionNumber":0},
        {"id":"001","versionNumber":10},
        {"id":"1","versionNumber":11},
        {"id":0,"versionNumber":0},
        {"id":-1,"versionNumber":3},
        {"id":"12345678-1234-1234-1234-123456789abc","versionNumber":7},
        {"id":18446744073709551615,"versionNumber":18446744073709551615},
        {"id":1.0,"versionNumber":1000},
        null, {"versionNumber":1000}
    ]`).array;
    JSONValue result = JSONValue("untouched");
    assert(tryLatestDocumentVersion(documents, JSONValue("001"), result));
    assert(result["versionNumber"].integer == 10);
    assert(tryLatestDocumentVersion(documents, JSONValue(1UL), result));
    assert(result["versionNumber"].integer == 99);
    assert(tryLatestDocumentVersion(documents, JSONValue("1"), result));
    assert(result["versionNumber"].integer == 11);
    assert(tryLatestDocumentVersion(documents, JSONValue(0), result));
    assert(result["versionNumber"].integer == 0);
    assert(tryLatestDocumentVersion(documents, JSONValue(-1), result));
    assert(result["versionNumber"].integer == 3);
    assert(tryLatestDocumentVersion(documents,
        JSONValue("12345678-1234-1234-1234-123456789abc"), result));
    assert(result["versionNumber"].integer == 7);
    assert(tryLatestDocumentVersion(documents, JSONValue(ulong.max), result));
    assert(result["versionNumber"].uinteger == ulong.max);

    result = JSONValue("untouched");
    assert(!tryLatestDocumentVersion(documents, JSONValue("missing"), result));
    assert(!tryLatestDocumentVersion(documents, JSONValue(1.0), result));
    assert(!tryLatestDocumentVersion(documents, JSONValue(""), result));
    assert(result.str == "untouched");

    auto ties = parseJSON(`[{"id":"x","versionNumber":2},{"id":"x","versionNumber":2}]`).array;
    assert(!tryLatestDocumentVersion(ties, JSONValue("x"), result));
    assert(result.str == "untouched");
    ties ~= parseJSON(`{"id":"x","versionNumber":3}`);
    assert(tryLatestDocumentVersion(ties, JSONValue("x"), result));
    assert(result["versionNumber"].integer == 3);

    foreach (bad; [`{"id":"x"}`, `{"id":"x","versionNumber":-1}`,
                   `{"id":"x","versionNumber":"4"}`, `{"id":"x","versionNumber":4.0}`]) {
        result = JSONValue("untouched");
        assert(!tryLatestDocumentVersion(ties ~ [parseJSON(bad)], JSONValue("x"), result));
        assert(result.str == "untouched");
    }
}
