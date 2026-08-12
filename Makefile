# Compiler and tools
CC = gcc
FLEX = flex

# Project files
TARGET = driver
LEXER = lexer.l
DRIVER = driver.c
LEX_OUTPUT = lex.yy.c

# Compiler flags
CFLAGS = -Wall -Wextra

# Default target
all: $(TARGET)

# Generate FLEX source
$(LEX_OUTPUT): $(LEXER)
	$(FLEX) $(LEXER)

# Compile lexer + driver
$(TARGET): $(LEX_OUTPUT) $(DRIVER)
	$(CC) $(CFLAGS) $(LEX_OUTPUT) $(DRIVER) -o $(TARGET)

# Remove generated files
clean:
	rm -f $(TARGET) $(LEX_OUTPUT) tokens.txt symTable.txt lexicalErrors.txt

.PHONY: all clean
