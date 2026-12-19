module uim.foundation.json;
public import uim.foundation.json.value : JSONValue, JSONType, JSONException, tryMember, requireMember, requireString;
public import uim.foundation.json.codec : parseDocument, serializeDocument, tryParseDocument;
public import uim.foundation.json.conversion : encodeDecimal, decodeDecimal, encodeIdentifier, decodeIdentifier, encodeQuantity, decodeQuantity, encodeError;

public import uim.foundation.json.mapping : JsonObject, JsonIgnore, JsonRequired, toJSON, fromJSON;

public import uim.foundation.json.pointer : pointerTokens, getPointer, tryPointer;
public import uim.foundation.json.patch : cloneDocument, jsonEqual, applyPatch;
public import uim.foundation.json.mergepatch : applyMergePatch;

public import uim.foundation.json.schema : validateSchema;

public import uim.foundation.json.schemageneration : generateSchema, MinLength, MaxLength, Minimum, Maximum, MinItems, MaxItems;

public import uim.foundation.json.versions : matchesDocumentFields, tryLatestDocumentVersion;
