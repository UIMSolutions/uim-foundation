// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.i18n.catalog;
import uim.foundation.i18n.locale : Locale;
import uim.foundation.i18n.message : validKey;
import uim.foundation.json : JSONValue, JSONType, parseDocument;
import uim.foundation.yaml : parseYaml;
import std.exception : enforce;
import std.utf : validate;
/// Value-like catalog. No mutable dictionary exposed.
struct TranslationCatalog {
    private Locale language_;
    private string[string] messages;
    this(Locale language,string[string] entries){
        enforce(language.isAssigned(),"Assigned locale required");
        enforce(entries.length<=10000,"Catalog entry limit");
        language_=language;
        size_t total;
        foreach(key,value;entries){
            enforce(validKey(key),"Invalid translation key");
            enforce(value.length<=65536&&value.length<=1_048_576-total,"Catalog text limit");
            validate(value);total+=value.length;
            messages[key]=value;
        }
    }
    Locale locale()const{return language_;}
    bool tryGet(string key,ref string value)const{
        auto found=key in messages;
        if(found is null)return false;
        value=*found;return true;
    }
    size_t count()const{return messages.length;}
    string[] keys()const{import std.algorithm : sort; auto result=messages.keys; result.sort; return result;}
}
TranslationCatalog catalogFromDocument(Locale locale,JSONValue doc){
    enforce(doc.type==JSONType.object,"Translation catalog must be an object");
    string[string] entries;
    foreach(key,value;doc.object){
        enforce(value.type==JSONType.string,"Translation values must be strings");
        entries[key]=value.str;
    }
    return TranslationCatalog(locale,entries);
}
TranslationCatalog catalogFromJSON(Locale locale,string source){return catalogFromDocument(locale,parseDocument(source));}
TranslationCatalog catalogFromYaml(Locale locale,string source){return catalogFromDocument(locale,parseYaml(source));}
unittest{
    import std.exception : assertThrown;
    auto c=catalogFromYaml(Locale("de"),"material.created: \"Angelegt\"\nempty: \"\"");
    string result="unchanged";
    assert(!c.tryGet("missing",result)&&result=="unchanged");
    assert(c.tryGet("empty",result)&&result=="");
    assert(c.tryGet("material.created",result)&&result=="Angelegt");
    assertThrown(catalogFromJSON(Locale("en"),"{\"x\":12}"));
}

enum CatalogConflict { reject, preferLater }
TranslationCatalog mergeCatalogs(TranslationCatalog[] catalogs,CatalogConflict conflict=CatalogConflict.reject){
    enforce(catalogs.length>0&&catalogs.length<=64,"Catalog layer limit");
    auto locale=catalogs[0].locale;
    string[string] entries;
    foreach(catalog;catalogs){
        enforce(catalog.locale.tag==locale.tag,"Catalog locale mismatch");
        foreach(key;catalog.keys()){
            enforce(conflict==CatalogConflict.preferLater||(key in entries)is null,"Duplicate translation key");
            string value;catalog.tryGet(key,value);entries[key]=value;
            enforce(entries.length<=10000,"Catalog entry limit");
        }
    }
    return TranslationCatalog(locale,entries);
}
struct CatalogDifference { string[] missing; string[] extra; }
/// Exact catalog comparison, without language fallback.
CatalogDifference compareCatalogs(TranslationCatalog reference,TranslationCatalog candidate){
    CatalogDifference result;
    string ignored;
    foreach(key;reference.keys())if(!candidate.tryGet(key,ignored))result.missing~=key;
    foreach(key;candidate.keys())if(!reference.tryGet(key,ignored))result.extra~=key;
    return result;
}
unittest{
    import std.exception : assertThrown;
    auto a=TranslationCatalog(Locale("de"),["save":"Speichern","cancel":"Abbrechen"]);
    auto b=TranslationCatalog(Locale("de"),["save":"Sichern"]);
    assertThrown(mergeCatalogs([a,b]));
    auto merged=mergeCatalogs([a,b],CatalogConflict.preferLater);
    string text;assert(merged.tryGet("save",text)&&text=="Sichern");
    assert(a.tryGet("save",text)&&text=="Speichern");
    auto difference=compareCatalogs(a,b);assert(difference.missing==["cancel"]);
}
