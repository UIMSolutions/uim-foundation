// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.i18n.plural;
import uim.foundation.i18n.locale : Locale;
import std.string : split;
import std.exception : enforce;
enum PluralCategory { zero, one, two, few, many, other }
/// Integer cardinal subset. Negative counts use magnitude, including long.min.
PluralCategory cardinalPlural(Locale locale,long count){
    auto language=locale.tag.split("-")[0];
    ulong n=count<0?cast(ulong)(-(count+1))+1:cast(ulong)count;
    auto mod10=n%10, mod100=n%100;
    switch(language){
        case "de":case "en":case "es":case "it":return n==1?PluralCategory.one:PluralCategory.other;
        case "fr":return n<=1?PluralCategory.one:PluralCategory.other;
        case "ja":case "zh":case "ko":return PluralCategory.other;
        case "ru":case "uk":
            if(mod10==1&&mod100!=11)return PluralCategory.one;
            if(mod10>=2&&mod10<=4&&!(mod100>=12&&mod100<=14))return PluralCategory.few;
            return PluralCategory.many;
        case "ar":
            if(n==0)return PluralCategory.zero;
            if(n==1)return PluralCategory.one;
            if(n==2)return PluralCategory.two;
            if(mod100>=3&&mod100<=10)return PluralCategory.few;
            if(mod100>=11&&mod100<=99)return PluralCategory.many;
            return PluralCategory.other;
        default:throw new Exception("Unsupported plural locale");
    }
}
unittest{
    assert(cardinalPlural(Locale("de"),1)==PluralCategory.one);
    assert(cardinalPlural(Locale("de"),long.min)==PluralCategory.other);
    assert(cardinalPlural(Locale("ru"),22)==PluralCategory.few);
    assert(cardinalPlural(Locale("ru"),11)==PluralCategory.many);
    assert(cardinalPlural(Locale("ar"),0)==PluralCategory.zero);
}
