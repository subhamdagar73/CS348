/* ============================================================
   a3_230101098_test.nc
   Comprehensive lexical test for a3_230101098.l
   Covers every token category and every error path.
   ============================================================ */

/* --- 1. KEYWORDS ------------------------------------------ */
/* Every keyword listed in the KEYWORD pattern */
break
default
return
void
case
float
short
double
char
for
signed
while
else
unsigned
long
Bool
continue
if
static
do
int
_Bool

/* --- 2. IDENTIFIERS --------------------------------------- */
/* Plain single-char identifier */
x
/* Multi-char, letters only */
myVar
/* Mixed letters and digits (digit NOT at start) */
abc123
/* Starts with uppercase */
FooBar
/* Single uppercase */
Z
/* Underscore is NOT in [A-Za-z], so 'a' is an ID, '_' will be unrecognized — tested below */
a
/* Identifiers that shadow keyword prefixes but aren't keywords */
integer
floatValue
charBuffer
returnCode
voidPtr
ifFlag
forLoop
whileFlag

/* --- 3. INTEGER CONSTANTS --------------------------------- */
/* Single non-zero digit */
1
9
/* Multi-digit */
42
100
1234567890

/* --- 4. FLOAT CONSTANTS ----------------------------------- */
/* Pattern: ([0-9]*\.[0-9]+) | ([0-9]+\.) */
/* Digits before dot, digits after */
3.14
0.5
10.0
/* No digits before dot */
.5
.001
.999
/* Digits before dot, nothing after */
1.
42.
0.
/* Both sides */
123.456

/* --- 5. CHARACTER CONSTANTS ------------------------------- */
/* Single printable character */
'a'
'Z'
'0'
'!'
/* Space character */
' '
/* Escape sequences – every ESC: \' \" \? \\ \a \b \f \n \r \t \v */
'\''
'\"'
'\?'
'\\'
'\a'
'\b'
'\f'
'\n'
'\r'
'\t'
'\v'

/* --- 6. STRING LITERALS ----------------------------------- */
/* Empty string */
""
/* Simple string */
"hello"
/* String with spaces */
"hello world"
/* All supported escape sequences inside a string */
"tab:\there newline:\n quote:\" backslash:\\ alert:\a"
"backspace:\b formfeed:\f carriage:\r vtab:\v question:\?"
/* String that contains single quote (no escape needed) */
"it's fine"

/* --- 7. MULTI-CHARACTER PUNCTUATORS (PUNC_MULTI) ---------- */
...
->
++
--
<<=
>>=
<<
>>
<=
>=
==
!=
&&
||
*=
/=
%=
+=
-=
&=
^=
|=

/* --- 8. SINGLE-CHARACTER PUNCTUATORS (PUNC_SINGLE) -------- */
[
]
(
)
{
}
.
&
*
+
-
~
!
/
%
<
>
^
|
?
:
;
=
,
#

/* --- 9. SINGLE-LINE COMMENTS ------------------------------ */
// this whole line is a comment and must produce NO tokens
// another single-line comment: int float break 123

/* --- 10. MULTI-LINE COMMENTS ------------------------------ */
/* starts here
   spans multiple lines
   ends here */

/* Nested-looking but still valid – inner /* is just text */
/* this /* is not nested */ validToken

/* --- 11. WHITESPACE (must be silently skipped) ------------ */
   	 	   /* tabs, spaces, form-feed, vertical-tab – no tokens */

/* --- 12. NEWLINES (must only increment line counter) ------ */


/* two blank lines above */

/* --- 13. THE ZERO LITERAL (special error case) ------------ */
/* The lexer has a dedicated rule: 0 → error "invalid integer constant" */
0

/* --- 14. BAD IDENTIFIERS (digit-leading) ------------------- */
/* Pattern BAD_ID: [0-9]+[A-Za-z][A-Za-z0-9]* */
1abc
2x
99foo
0z
123bar456

/* --- 15. UNTERMINATED STRING LITERAL (error) -------------- */
/* A string that has a newline before the closing quote */
"unterminated string
/* the newline above triggers the unterminated-string error rule */

/* --- 16. UNTERMINATED CHARACTER CONSTANT (error) ---------- */
'unterminated char
/* the newline above triggers the unterminated-char error rule */

/* --- 17. UNRECOGNIZED / ILLEGAL TOKENS (error) ------------ */
/* Underscore alone is not in the alphabet of any valid pattern */
_
/* At-sign */
@
/* Dollar sign */
$
/* Backtick */
`

/* --- 18. UNTERMINATED MULTI-LINE COMMENT (must be LAST) --- */
/* WARNING: the block below intentionally has no closing delimiter.
   The lexer should report "unterminated multi-line comment" and
   return 0.  Everything after this line will NOT be tokenised.  */
/* start of unterminated comment
