CC      = gcc
CFLAGS  = -Wall -Wextra
TARGET  = a.out
ROLL    = a4_230101098

LEX_SRC  = $(ROLL).l
YACC_SRC = $(ROLL).y
TEST_IN  = $(ROLL)_test.nc

LEX_OUT  = lex.yy.c
YACC_OUT = y.tab.c
YACC_HDR = y.tab.h

.PHONY: all run clean

all: $(TARGET)

$(TARGET): $(LEX_OUT) $(YACC_OUT)
	$(CC) $(CFLAGS) -o $(TARGET) $(LEX_OUT) $(YACC_OUT) -lfl

$(LEX_OUT): $(LEX_SRC) $(YACC_HDR)
	flex $(LEX_SRC)

$(YACC_OUT) $(YACC_HDR): $(YACC_SRC)
	yacc -d $(YACC_SRC)

run: $(TARGET)
	./$(TARGET) < $(TEST_IN)

clean:
	rm -f $(LEX_OUT) $(YACC_OUT) $(YACC_HDR) y.output $(TARGET)
