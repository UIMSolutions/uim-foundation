// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.i18n.message;
import std.exception : enforce;
import std.array : appender;
package bool validKey(string key){
    if(key.length==0||key.length>128)return false;
    foreach(c;key)if(!(c>='a'&&c<='z'||c>='A'&&c<='Z'||c>='0'&&c<='9'||c=='_'||c=='.'||c=='-'))return false;
    return true;
}
/// Named {parameter} substitution. {{ and }} escape braces.
/// Parameters inserted literally, never evaluated or recursively substituted.
string formatMessage(string pattern,string[string] parameters=null,size_t maxBytes=65536){
    auto output=appender!string();
    void put(string text){enforce(text.length<=maxBytes-output.data.length,"Message output limit");output.put(text);}
    for(size_t i=0;i<pattern.length;){
        auto c=pattern[i++];
        if(c=='{'){
            if(i<pattern.length&&pattern[i]=='{'){++i;put("{");continue;}
            auto begin=i;
            while(i<pattern.length&&pattern[i]!='}')++i;
            enforce(i<pattern.length,"Unclosed message parameter");
            auto key=pattern[begin..i++];
            enforce(validKey(key),"Invalid message parameter");
            auto value=key in parameters;
            enforce(value !is null,"Missing message parameter");
            put(*value);
        }else if(c=='}'){
            enforce(i<pattern.length&&pattern[i]=='}',"Unmatched message brace");
            ++i;put("}");
        }else put(pattern[i-1..i]);
    }
    return output.data;
}
unittest{
    import std.exception : assertThrown;
    assert(formatMessage("{{{name}}}",["name":"{literal}"])=="{{literal}}");
    assert(formatMessage("Hallo {name}",["name":"Müller"])=="Hallo Müller");
    assertThrown(formatMessage("{missing}"));
    assertThrown(formatMessage("}"));
    assertThrown(formatMessage("{x}",["x":"123"],2));
}
