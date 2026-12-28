// Copyright (c) 2018-2027 Ozan Nurettin Süel (UIMSOlutions).
// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2027 Ozan Nurettin Süel
module uim.foundation.xml.xpath.parser;
import uim.foundation.xml.xpath.ast;
import uim.foundation.xml.parser : checkName;
import std.exception : enforce;
import std.conv : to;
import std.string : startsWith, strip;

/// Restricted location-path parser. No general expression evaluation.
Path parseXPath(string expression,size_t maxSteps=64) {
    enforce(expression.length>0&&expression.length<=8192,"XPath expression size");
    Path result;
    size_t pos;
    bool take(string token){
        if(!expression[pos..$].startsWith(token))return false;
        pos+=token.length;return true;
    }
    void spaces(){while(pos<expression.length&&(expression[pos]==' '||expression[pos]=='\t'||expression[pos]=='\n'||expression[pos]=='\r'))++pos;}
    string name(bool wildcard=false){
        if(wildcard&&take("*"))return "*";
        auto begin=pos;
        while(pos<expression.length){
            auto c=expression[pos];
            if(!(c>='a'&&c<='z'||c>='A'&&c<='Z'||c>='0'&&c<='9'||c=='_'||c=='-'||c=='.'||c==':'))break;
            ++pos;
        }
        auto n=expression[begin..pos];checkName(n);return n;
    }
    Axis axis;
    if(take("//")){result.absolute=true;axis=Axis.descendant;}
    else if(take("/"))result.absolute=true;
    else if(take(".//"))axis=Axis.descendant;
    else if(take("./")){}
    while(true){
        enforce(pos<expression.length,"Missing XPath step");
        if(take("text()")){
            result.projection=Projection.text;
            enforce(axis==Axis.child&&pos==expression.length&&result.steps.length>0,"Unsupported text projection");
            break;
        }
        if(take("@")){
            result.projection=Projection.attribute;result.attribute=name();
            enforce(axis==Axis.child&&pos==expression.length&&result.steps.length>0,"Unsupported attribute projection");
            break;
        }
        enforce(result.steps.length<maxSteps,"XPath step limit");
        Step step;step.axis=axis;step.name=name(true);
        if(take("[")){
            spaces();
            if(take("@")){
                step.attribute=name();spaces();
                if(take("=")){
                    spaces();enforce(pos<expression.length&&(expression[pos]=='"'||expression[pos]=='\''),"Expected XPath literal");
                    auto quote=expression[pos++];auto begin=pos;
                    while(pos<expression.length&&expression[pos]!=quote)++pos;
                    enforce(pos<expression.length,"Unclosed XPath literal");
                    step.expected=expression[begin..pos];++pos;step.predicate=PredicateKind.equals;
                }else step.predicate=PredicateKind.exists;
            }else{
                auto begin=pos;
                while(pos<expression.length&&expression[pos]>='0'&&expression[pos]<='9')++pos;
                enforce(pos>begin,"Unsupported XPath predicate");
                step.position=expression[begin..pos].to!size_t;
                enforce(step.position>0,"XPath position must be positive");
                step.predicate=PredicateKind.position;
            }
            spaces();enforce(take("]"),"Unclosed XPath predicate");
        }
        result.steps~=step;
        if(pos==expression.length)break;
        if(take("//"))axis=Axis.descendant;
        else {enforce(take("/"),"Unsupported XPath syntax");axis=Axis.child;}
    }
    return result;
}
unittest {
    import std.exception : assertThrown;
    auto p=parseXPath("//a[@id='a/b']/b/text()");
    assert(p.steps.length==2&&p.steps[0].expected=="a/b"&&p.projection==Projection.text);
    assertThrown(parseXPath("//a[0]"));
    assertThrown(parseXPath("//a[1][2]"));
    assertThrown(parseXPath("//a/"));
}
