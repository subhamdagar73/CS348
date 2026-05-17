%{
#include "y.tab.h"
#include <stdlib.h>
#include <stdio.h>
%}

alpha       [A-Za-z_]
num         [0-9]
ident       {alpha}({alpha}|{num})*
iconst      {num}+
fconst      ({num}+"."{num}*|{num}*"."{num}+)([eE][+-]?{num}+)?
econst      {num}+([eE][+-]?{num}+)
cconst      \'([^\\\n]|(\\.))+\'
strconst    \"([^\\\n]|(\\.))*\"

%%

"void"              { return VOID; }
"char"              { return CHAR; }
"short"             { return SHORT; }
"int"               { return INT; }
"long"              { return LONG; }
"float"             { return FLOAT; }
"double"            { return DOUBLE; }
"signed"            { return SIGNED; }
"unsigned"          { return UNSIGNED; }
"static"            { return STATIC; }
"_Bool"             { return BOOL; }
"bool"              { return BOOL; }

"if"                { return IF; }
"else"              { return ELSE; }
"do"                { return DO; }
"while"             { return WHILE; }
"for"               { return FOR; }
"break"             { return BREAK; }
"continue"          { return CONTINUE; }
"return"            { return RETURN; }
"case"              { return CASE; }
"default"           { return DEFAULT; }

"=="                { return EQ_OP; }
"!="                { return NE_OP; }
"<="                { return LE_OP; }
">="                { return GE_OP; }
"<<"                { return LEFT_OP; }
">>"                { return RIGHT_OP; }
"++"                { return INC_OP; }
"--"                { return DEC_OP; }
"&&"                { return AND_OP; }
"||"                { return OR_OP; }
"..."               { return ELLIPSIS; }

"*="                { return MUL_ASSIGN; }
"/="                { return DIV_ASSIGN; }
"%="                { return MOD_ASSIGN; }
"+="                { return ADD_ASSIGN; }
"-="                { return SUB_ASSIGN; }
"<<="               { return LEFT_ASSIGN; }
">>="               { return RIGHT_ASSIGN; }
"&="                { return AND_ASSIGN; }
"^="                { return XOR_ASSIGN; }
"|="                { return OR_ASSIGN; }

{fconst}            { return CONSTANT; }
{econst}            { return CONSTANT; }
{iconst}            { return CONSTANT; }
{cconst}            { return CONSTANT; }
{strconst}          { return STRING_LITERAL; }
{ident}             { return IDENTIFIER; }

"//"[^\n]*          { /* ignore single-line comments */ }
"/*"([^*]|\*+[^*/])*\*+"/"  { /* ignore block comments */ }
[ \t\r\n]+          { /* ignore whitespace */ }

"("  { return '('; }
")"  { return ')'; }
"{"  { return '{'; }
"}"  { return '}'; }
"["  { return '['; }
"]"  { return ']'; }
";"  { return ';'; }
","  { return ','; }
":"  { return ':'; }
"?"  { return '?'; }
"."  { return '.'; }
"+"  { return '+'; }
"-"  { return '-'; }
"*"  { return '*'; }
"/"  { return '/'; }
"%"  { return '%'; }
"&"  { return '&'; }
"|"  { return '|'; }
"^"  { return '^'; }
"~"  { return '~'; }
"!"  { return '!'; }
"<"  { return '<'; }
">"  { return '>'; }
"="  { return '='; }

.    { return yytext[0]; }

%%

int yywrap(void) {
    return 1;
}
