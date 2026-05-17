# Assignment 4 - Parser for nanoC

This submission contains:
- `a4_230101098.l`: Flex specification for nanoC tokens.
- `a4_230101098.y`: Bison/Yacc specification for nanoC phrase-structure grammar subset.
- `Makefile`: Build and run commands.
- `a4_230101098_test.nc`: Test input covering declarations, expressions, loops, conditionals, labels, and jumps.

## Build

```sh
make
```

## Run test

```sh
make run
```

Expected output on successful parse:

```
Parsing completed successfully.
```