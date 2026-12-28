// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.i18n.service;
import uim.foundation.i18n.locale : Locale;
import uim.foundation.i18n.catalog : TranslationCatalog;
import uim.foundation.i18n.message : formatMessage,validKey;
import std.exception : enforce;
enum MissingTranslation { returnKey, reject }
/// Instance-local catalog registry. Configure before publication or synchronize externally.
final class TranslationService {
    private TranslationCatalog[string] catalogs;
    private Locale fallback;
    private MissingTranslation missing;
    this(Locale fallback=Locale.init,MissingTranslation missing=MissingTranslation.returnKey){
        this.fallback=fallback;this.missing=missing;
    }
    bool register(TranslationCatalog catalog){
        auto tag=catalog.locale.tag;
        if((tag in catalogs)!is null)return false;
        enforce(catalogs.length<256,"Translation locale limit");
        catalogs[tag]=catalog;return true;
    }
    bool tryTranslate(string key,Locale locale,ref string result,string[string] parameters=null){
        enforce(validKey(key),"Invalid translation key");
        auto candidates=locale.fallbackTags();
        if(fallback.isAssigned)candidates~=fallback.fallbackTags();
        foreach(tag;candidates){
            auto catalog=tag in catalogs;
            string pattern;
            if(catalog !is null&&catalog.tryGet(key,pattern)){
                auto text=formatMessage(pattern,parameters);
                result=text;return true;
            }
        }
        return false;
    }
    /// Resolve plural category in each candidate catalog's own language.
    /// Unsupported plural languages throw rather than guessing a rule.
    string translatePlural(string key,Locale locale,long count,string[string] parameters=null){
        import uim.foundation.i18n.plural : cardinalPlural;
        import std.conv : to;
        enforce(validKey(key),"Invalid translation key");
        auto args=parameters.dup;args["count"]=count.to!string;
        auto candidates=locale.fallbackTags();
        if(fallback.isAssigned)candidates~=fallback.fallbackTags();
        foreach(tag;candidates){
            auto catalog=tag in catalogs;
            if(catalog is null)continue;
            auto category=cardinalPlural(Locale(tag),count).to!string;
            string pattern;
            if(catalog.tryGet(key~"."~category,pattern)||catalog.tryGet(key~".other",pattern))
                return formatMessage(pattern,args);
        }
        enforce(missing==MissingTranslation.returnKey,"Missing plural translation");
        return key;
    }
    string translate(string key,Locale locale,string[string] parameters=null){
        string result;
        if(tryTranslate(key,locale,result,parameters))return result;
        enforce(missing==MissingTranslation.returnKey,"Missing translation");
        return key;
    }
}
unittest{
    import uim.foundation.i18n.catalog : catalogFromJSON;
    import std.exception : assertThrown;
    auto service=new TranslationService(Locale("en"));
    assert(service.register(catalogFromJSON(Locale("de"),"{\"hello\":\"Hallo {name}\",\"empty\":\"\"}")));
    assert(service.register(catalogFromJSON(Locale("de-CH"),"{\"hello\":\"Grüezi {name}\"}")));
    assert(service.register(catalogFromJSON(Locale("en"),"{\"bye\":\"Goodbye\"}")));
    assert(service.translate("hello",Locale("de-CH"),["name":"Anna"])=="Grüezi Anna");
    assert(service.translate("hello",Locale("de-DE"),["name":"Anna"])=="Hallo Anna");
    assert(service.translate("bye",Locale("de-DE"))=="Goodbye");
    assert(service.translate("empty",Locale("de-DE"))=="");
    assert(service.translate("missing",Locale("de-DE"))=="missing");
    assert(!service.register(catalogFromJSON(Locale("DE"),"{}")));
    string result="unchanged";
    assert(!service.tryTranslate("missing",Locale("de"),result)&&result=="unchanged");
    assertThrown(service.translate("hello",Locale("de")));
    auto strict=new TranslationService(Locale.init,MissingTranslation.reject);
    assertThrown(strict.translate("missing",Locale("en")));
}

unittest{
    import uim.foundation.i18n.catalog : TranslationCatalog;
    auto s=new TranslationService(Locale("en"));
    s.register(TranslationCatalog(Locale("en"),["items.one":"{count} item","items.other":"{count} items"]));
    assert(s.translatePlural("items",Locale("de"),2)=="2 items");
    assert(s.translatePlural("items",Locale("en"),1)=="1 item");
}
