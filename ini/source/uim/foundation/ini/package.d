/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.ini;
public import uim.foundation.ini.model : IniDocument, IniLimits, IniException;
public import uim.foundation.ini.codec : parseIni, serializeIni;

@safe unittest {
    auto doc = parseIni("[app]\nname=demo");
    string name;
    assert(doc.tryGet("app", "name", name) && name == "demo");
    assert(serializeIni(doc) == "[app]\nname=demo\n");
}
