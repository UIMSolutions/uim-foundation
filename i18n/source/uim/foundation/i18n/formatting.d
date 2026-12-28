// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.i18n.formatting;
import uim.foundation.i18n.locale : Locale;
import uim.foundation.types : FixedDecimal;
import std.datetime : Date, TimeOfDay;
import std.conv : to;
import std.string : indexOf;
import std.exception : enforce;
private struct FormatProfile { string group; string decimal; string dateOrder; }
private FormatProfile profile(Locale locale){
    switch(locale.tag){
        case "de":case "de-DE":case "de-AT":return FormatProfile(".",",","DMY");
        case "de-CH":return FormatProfile("’",".","DMY");
        case "en":case "en-US":return FormatProfile(",",".","MDY");
        case "en-GB":return FormatProfile(",",".","DMYslash");
        case "fr":case "fr-FR":return FormatProfile("\u202f",",","DMYslash");
        default:throw new Exception("Unsupported formatting locale");
    }
}
private string grouped(string canonical,FormatProfile p,bool grouping){
    bool negative=canonical.length&&canonical[0]=='-';
    auto value=negative?canonical[1..$]:canonical;
    auto dot=value.indexOf('.');
    auto integer=dot<0?value:value[0..dot];
    string result=negative?"-":"";
    foreach(i,c;integer){
        if(grouping&&i>0&&(integer.length-i)%3==0)result~=p.group;
        result~=c;
    }
    if(dot>=0)result~=p.decimal~value[dot+1..$];
    return result;
}
string formatInteger(long value,Locale locale,bool grouping=true){
    return grouped(value.to!string,profile(locale),grouping);
}
string formatDecimal(uint Scale)(FixedDecimal!Scale value,Locale locale,bool grouping=true){
    return grouped(value.toString(),profile(locale),grouping);
}
private string two(int value){return (value<10?"0":"")~value.to!string;}
string formatDate(Date value,Locale locale){
    auto p=profile(locale);
    enforce(value.year>=1&&value.year<=9999,"Unsupported date year");
    string year=value.year.to!string;
    while(year.length<4)year="0"~year;
    auto month=two(value.month),day=two(value.day);
    if(p.dateOrder=="MDY")return month~"/"~day~"/"~year;
    if(p.dateOrder=="DMYslash")return day~"/"~month~"/"~year;
    return day~"."~month~"."~year;
}
/// Explicit 24-hour time, no implicit timezone or locale-specific day periods.
string formatTime(TimeOfDay value){
    return two(value.hour)~":"~two(value.minute)~":"~two(value.second);
}
unittest{
    import uim.foundation.types : Decimal;
    import std.exception : assertThrown;
    assert(formatInteger(long.min,Locale("en-US"))=="-9,223,372,036,854,775,808");
    assert(formatDecimal(Decimal.parse("1250.5"),Locale("de-DE"))=="1.250,500000");
    assert(formatDecimal(Decimal.parse("1250.5"),Locale("en-US"))=="1,250.500000");
    assert(formatDate(Date(2026,12,15),Locale("de-DE"))=="15.12.2026");
    assert(formatDate(Date(2026,12,15),Locale("en-US"))=="12/15/2026");
    assert(formatTime(TimeOfDay(9,5,3))=="09:05:03");
    assertThrown(formatInteger(1,Locale("ja")));
}
