# Assignment 3 - nanoC Lexer (Flex)

This submission contains a Flex-based lexer for the nanoC lexical grammar in the assignment PDF.

## Files

- `a3_230101098.l`: Flex specification (tokens, comments, errors, symbol table handling)
- `Makefile`: Build/run/clean targets
- `a3_230101098_test.nc`: Test program covering lexical rules and error cases
- `a3_230101098_token.txt`: Generated token stream with line numbers (after run)
- `a3_230101098_st.txt`: Generated symbol table (after run)

## Build and Run

```bash
make
make run
```

## Notes

- The lexer writes:
  - token output to `a3_230101098_token.txt`
  - symbol table output to `a3_230101098_st.txt`
- Lexical errors are reported with line numbers in both stderr and token output.
