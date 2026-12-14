module uim.foundation.json;
public import uim.foundation.json.value : JSONValue, JSONType, JSONException, tryMember, requireMember, requireString;
public import uim.foundation.json.codec : parseDocument, serializeDocument, tryParseDocument;
public import uim.foundation.json.conversion : encodeDecimal, decodeDecimal, encodeIdentifier, decodeIdentifier, encodeQuantity, decodeQuantity, encodeError;

public import uim.foundation.json.mapping : JsonObject, JsonIgnore, JsonRequired, toJSON, fromJSON;
