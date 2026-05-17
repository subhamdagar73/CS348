LEX_FILE = a3_230101098.l
LEX_C = lex.yy.c
LEX_FLAGS = -lfl
TARGET = a.out
TEST_FILE = a3_230101098_test.nc

.PHONY: all run clean

all: $(TARGET)

$(TARGET): $(LEX_FILE)
	flex $(LEX_FILE)
	gcc $(LEX_C) -o $(TARGET) $(LEX_FLAGS)

run: $(TARGET)
	./$(TARGET) < $(TEST_FILE) || true

clean:
	rm -f $(TARGET) $(LEX_C) a3_230101098_token.txt a3_230101098_st.txt
