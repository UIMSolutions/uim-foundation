// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.i18n.locale;
import std.string : split, toLower, toUpper;
import std.exception : enforce;
private bool letters(string s){foreach(c;s)if(!(c>='a'&&c<='z'||c>='A'&&c<='Z'))return false;return true;}
private bool digits(string s){foreach(c;s)if(c<'0'||c>'9')return false;return true;}
/// Restricted language[-Script][-REGION] tag, not full BCP 47.
struct Locale {
    private string tag_;
    this(string input){
        auto parts=input.split("-");
        enforce(parts.length>=1&&parts.length<=3,"Unsupported locale tag");
        enforce(parts[0].length>=2&&parts[0].length<=3&&letters(parts[0]),"Invalid language");
        tag_=parts[0].toLower;
        size_t i=1;
        if(i<parts.length&&parts[i].length==4&&letters(parts[i])){
            auto s=parts[i++].toLower;
            tag_~="-"~s[0..1].toUpper~s[1..$];
        }
        if(i<parts.length){
            auto s=parts[i++];
            enforce(s.length==2&&letters(s)||s.length==3&&digits(s),"Invalid region");
            tag_~="-"~s.toUpper;
        }
        enforce(i==parts.length,"Unsupported locale subtag");
    }
    bool isAssigned()const{return tag_.length>0;}
    string tag()const{enforce(isAssigned(),"Unassigned locale");return tag_;}
    string[] fallbackTags()const{
        auto current=tag();
        string[] result=[current];
        import std.string : lastIndexOf;
        while(true){
            auto index=current.lastIndexOf('-');
            if(index<0)break;
            current=current[0..index];result~=current;
        }
        return result;
    }
}
unittest{
    import std.exception : assertThrown;
    assert(Locale("ZH-hant-tw").tag=="zh-Hant-TW");
    assert(Locale("zh-Hant-TW").fallbackTags()==["zh-Hant-TW","zh-Hant","zh"]);
    assert(Locale("de-de").tag=="de-DE");
    assertThrown(Locale("de_DE"));
    assertThrown(Locale("en-US-x-private"));
    assertThrown(Locale.init.tag);
}
