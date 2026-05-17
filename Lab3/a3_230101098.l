%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_SYMBOLS 2048
#define MAX_ID_LEN 256

typedef struct {
    char name[MAX_ID_LEN];
    int first_line;
} Symbol;

static Symbol symbol_table[MAX_SYMBOLS];
static int symbol_count = 0;
static int line_num = 1;
static int error_count = 0;

static FILE *token_file = NULL;
static FILE *st_file = NULL;

static void emit_token(const char *token_type, const char *lexeme) {
    fprintf(token_file, "Line %-4d <%s, %s>\n", line_num, token_type, lexeme);
}

static void report_error(const char *message, const char *lexeme) {
    error_count++;
    fprintf(stderr, "Error at line %d: %s [%s]\n", line_num, message, lexeme);
    fprintf(token_file, "Line %-4d <ERROR, %s [%s]>\n", line_num, message, lexeme);
}

static int find_symbol(const char *name) {
    int i;
    for (i = 0; i < symbol_count; i++) {
        if (strcmp(symbol_table[i].name, name) == 0) {
            return i;
        }
    }
    return -1;
}

static void add_symbol(const char *name) {
    if (find_symbol(name) != -1) {
        return;
    }
    if (symbol_count >= MAX_SYMBOLS) {
        report_error("symbol table overflow", name);
        return;
    }
    strncpy(symbol_table[symbol_count].name, name, MAX_ID_LEN - 1);
    symbol_table[symbol_count].name[MAX_ID_LEN - 1] = '\0';
    symbol_table[symbol_count].first_line = line_num;
    symbol_count++;
}

static void dump_symbol_table(void) {
    int i;
    fprintf(st_file, "%-8s %-24s %-10s\n", "Index", "Identifier", "FirstLine");
    fprintf(st_file, "%-8s %-24s %-10s\n", "-----", "------------------------", "---------");
    for (i = 0; i < symbol_count; i++) {
        fprintf(st_file, "%-8d %-24s %-10d\n", i + 1, symbol_table[i].name, symbol_table[i].first_line);
    }
}
%}

%option noyywrap nounput noinput
%x COMMENT

ID              [A-Za-z][A-Za-z0-9]*
INT_CONST       [1-9][0-9]*
FLOAT_CONST     (([0-9]*\.[0-9]+)|([0-9]+\.))
ESC             \\['\"?\\abfnrtv]
CHAR_CONST      \'([^\'\\\n]|{ESC})+\'
STR_LIT         \"([^\"\\\n]|{ESC})*\"
BAD_ID          [0-9]+[A-Za-z][A-Za-z0-9]*
KEYWORD         (break|default|return|void|case|float|short|double|char|for|signed|while|else|unsigned|long|Bool|continue|if|static|do|int|_Bool)
PUNC_MULTI      (\.\.\.|->|\+\+|--|<<=|>>=|<<|>>|<=|>=|==|!=|&&|\|\||\*=|\/=|%=|\+=|-=|&=|\^=|\|=)
PUNC_SINGLE     [\[\]\(\)\{\}\.&\*\+\-~!/%<>\^|\?:;=,#]

%%

\/\*                            { BEGIN(COMMENT); }
<COMMENT>\*\/                   { BEGIN(INITIAL); }
<COMMENT>\n                     { line_num++; }
<COMMENT>.                      { /* skip comment content */ }
<COMMENT><<EOF>>                { report_error("unterminated multi-line comment", "/*"); return 0; }

\/\/[^\n]*                      { /* skip single-line comment */ }
[ \t\r\f\v]+                    { /* skip whitespace */ }
\n                              { line_num++; }

\"([^\"\\\n]|{ESC})*\n          { report_error("unterminated string literal", yytext); line_num++; }
\'([^\'\\\n]|{ESC})*\n          { report_error("unterminated character constant", yytext); line_num++; }

{KEYWORD}                       { emit_token("KEYWORD", yytext); }

{STR_LIT}                       { emit_token("STRING_LITERAL", yytext); }
{CHAR_CONST}                    { emit_token("CHAR_CONST", yytext); }
{FLOAT_CONST}                   { emit_token("FLOAT_CONST", yytext); }
{INT_CONST}                     { emit_token("INT_CONST", yytext); }

{PUNC_MULTI}                    { emit_token("PUNCTUATOR", yytext); }
{PUNC_SINGLE}                   { emit_token("PUNCTUATOR", yytext); }

{ID}                            { emit_token("IDENTIFIER", yytext); add_symbol(yytext); }

0                               { report_error("invalid integer constant (grammar expects nonzero start)", yytext); }
{BAD_ID}                        { report_error("invalid identifier (cannot start with digit)", yytext); }

.                               { report_error("unrecognized token", yytext); }

%%

int main(void) {
    token_file = fopen("a3_230101098_token.txt", "w");
    if (!token_file) {
        perror("failed to open token output file");
        return 1;
    }

    st_file = fopen("a3_230101098_st.txt", "w");
    if (!st_file) {
        perror("failed to open symbol table output file");
        fclose(token_file);
        return 1;
    }

    yylex();
    dump_symbol_table();

    fclose(token_file);
    fclose(st_file);

    return (error_count > 0) ? 1 : 0;
}
