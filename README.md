# tinyC Lexical Analyzer

A **Flex-based lexical analyzer for tinyC**, a scoped subset of the C programming language. The project performs lexical analysis on a C-like source file, identifies valid lexical elements, generates a structured token stream, maintains a symbol table, and reports lexical errors.

The implementation is written using **Flex and C**, with the lexer specification kept independent from the driver program.

---

## Table of Contents

* [Overview](#overview)
* [What is tinyC?](#what-is-tinyc)
* [Project Objectives](#project-objectives)
* [Features](#features)
* [Supported Lexical Elements](#supported-lexical-elements)

  * [Keywords](#keywords)
  * [Identifiers](#identifiers)
  * [Integer Constants](#integer-constants)
  * [Floating-Point Constants](#floating-point-constants)
  * [Character Constants](#character-constants)
  * [String Literals](#string-literals)
  * [Punctuators and Operators](#punctuators-and-operators)
  * [Comments](#comments)
* [Lexical Error Detection](#lexical-error-detection)
* [Symbol Table](#symbol-table)
* [Token Stream](#token-stream)
* [Project Architecture](#project-architecture)
* [Project Structure](#project-structure)
* [Requirements](#requirements)
* [Building the Project](#building-the-project)
* [Running the Lexer](#running-the-lexer)
* [Generated Output](#generated-output)
* [Testing](#testing)
* [Example](#example)
* [Design Details](#design-details)
* [Longest-Match Rule](#longest-match-rule)
* [Error Recovery](#error-recovery)
* [Scope and Limitations](#scope-and-limitations)
* [Technologies Used](#technologies-used)
* [Future Extensions](#future-extensions)
* [References](#references)
* [Author](#author)

---

# Overview

The **tinyC Lexical Analyzer** is a compiler front-end component responsible for converting a source program into a sequence of meaningful lexical units called **tokens**.

The lexer reads a tinyC source program character by character and groups the input into lexical elements such as:

* keywords
* identifiers
* integer constants
* floating-point constants
* character constants
* string literals
* punctuators
* operators

Whitespace and comments are recognized but ignored during token generation.

In addition to producing the token stream, the lexer maintains a **symbol table** containing unique identifiers and literals and records lexical errors encountered during scanning.

The project uses **Flex (Fast Lexical Analyzer Generator)** to describe the lexical rules and a separate **C driver program** to initialize the input/output streams and invoke the lexer.

---

# What is tinyC?

tinyC is a deliberately restricted subset of the C language used to study the lexical-analysis phase of a compiler.

The lexical specification is based on the lexical conventions of the **ISO/IEC 9899:1999 (C99)** standard, while limiting the language to the constructs relevant to this project.

The project focuses exclusively on **lexical analysis**.

The lexer therefore answers questions such as:

> "Is this sequence of characters a valid identifier?"

> "Is this `25.5` an integer or floating-point constant?"

> "Is `+=` a single compound operator?"

> "Is this string literal properly terminated?"

> "Is `9value` a valid identifier?"

It does **not** determine whether the resulting tokens form a syntactically valid C program.

---

# Project Objectives

The project has four primary objectives:

### 1. Token Recognition

Recognize the lexical elements supported by tinyC and classify them into appropriate token categories.

### 2. Structured Token Generation

For every valid token, record:

* source line number
* token category
* matched lexeme

and write the resulting token stream to `tokens.txt`.

### 3. Symbol Table Construction

Maintain a symbol table containing unique identifiers and literals encountered during lexical analysis.

Each entry stores:

* index
* lexeme
* lexical type
* first occurrence line number

### 4. Lexical Error Reporting

Detect and report malformed lexical constructs while allowing the lexer to continue scanning whenever recovery is possible.

Errors are written to `lexicalErrors.txt`.

---

# Features

The lexer supports the following functionality:

* [x] C/tinyC keyword recognition
* [x] Identifier recognition
* [x] Integer constants
* [x] Floating-point constants
* [x] Exponent notation
* [x] Character constants
* [x] Escape sequences
* [x] String literals
* [x] Single-character punctuators
* [x] Compound operators
* [x] Single-line comments
* [x] Multi-line comments
* [x] Whitespace handling
* [x] Line number tracking
* [x] Structured token generation
* [x] Symbol table generation
* [x] Duplicate symbol detection
* [x] Lexical error reporting
* [x] Recoverable error handling
* [x] Separate C driver program
* [x] Makefile-based compilation
* [x] Comprehensive test input

---

# Supported Lexical Elements

## Keywords

The lexer recognizes the following tinyC keywords:

```text
auto
enum
restrict
unsigned
break
extern
return
void
case
float
short
volatile
char
for
signed
while
const
goto
sizeof
Bool
continue
if
static
Complex
default
inline
struct
Imaginary
do
int
switch
double
long
typedef
else
register
union
```

Keywords are returned as keyword tokens and are **not inserted into the symbol table**.

For example:

```c
int
return
while
```

are recognized as keywords rather than identifiers.

---

# Identifiers

Identifiers consist of letters, digits, and underscores, with the restriction that the first character must be a letter or underscore.

Examples of valid identifiers:

```c
x
count
value
student_name
_temp
number123
```

Examples of invalid identifiers:

```text
9value
25abc
```

An identifier beginning with a digit is treated as a lexical error rather than being split into multiple valid tokens.

---

# Integer Constants

The lexer recognizes decimal integer constants consisting of one or more digits, with the integer form beginning with a non-zero digit according to the tinyC lexical specification.

Examples:

```c
10
25
100
999
```

Integer constants are classified separately from floating-point constants.

Example token:

```text
<INTEGER_CONSTANT, 25>
```

---

# Floating-Point Constants

The lexer supports multiple floating-point representations.

Examples include:

```text
25.5
.75
6.
1.25e3
4E-2
10e5
2E+3
```

The lexer distinguishes floating-point constants from integer constants.

For example:

```text
25
```

is an integer constant, while:

```text
25.5
```

is a floating-point constant.

Exponent notation is also supported:

```text
1.25e3
4E-2
2E+3
```

---

# Character Constants

Character constants are enclosed within single quotes.

Examples:

```c
'a'
'x'
'A'
```

The lexer also supports valid escape sequences such as:

```c
'\n'
'\t'
'\\'
'\''
```

Supported escape sequences include:

```text
\a
\b
\f
\n
\r
\t
\v
\\
\'
\"
?
```

Character constants are treated as literals for symbol-table purposes.

---

# String Literals

String literals are enclosed within double quotes.

Examples:

```c
"Hello"
"Hello\nWorld"
"Compiler\tLab"
```

Escape sequences can occur inside strings.

For example:

```c
"Hello\nWorld"
```

contains an escaped newline sequence rather than an actual newline inside the literal.

The lexer ensures that comment delimiters appearing inside string literals are treated as part of the string rather than as comment delimiters.

For example:

```c
"this is not a /* comment */"
```

is recognized as a string literal.

---

# Punctuators and Operators

The lexer recognizes both single-character punctuators/operators and compound operators.

## Single-character symbols

Examples include:

```text
[ ] ( ) { } .
& * + - ~ !
/ % < >
^ | =
, #
```

## Compound operators

The lexer supports operators such as:

```text
++
--
->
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
<<=
>>=
&=
^=
|=
```

For example:

```c
count += 10;
```

is recognized as:

```text
IDENTIFIER
ASSIGNMENT_OPERATOR / compound operator
INTEGER_CONSTANT
PUNCTUATOR
```

rather than incorrectly splitting `+=` into:

```text
+
=
```

---

# Comments

The lexer supports both major C-style comment forms.

## Single-Line Comments

Single-line comments begin with:

```text
//
```

Everything following the delimiter up to the next newline is treated as a comment.

Example:

```c
int count = 10; // initialize count
```

The comment is ignored and does not generate tokens.

---

## Multi-Line Comments

Multi-line comments begin with:

```text
/*
```

and terminate with:

```text
*/
```

Example:

```c
/*
    This is a
    multi-line comment.
*/

int x = 10;
```

The entire comment is ignored.

Comments do not nest.

For example, the lexer does not interpret:

```c
/*
    outer comment
    /* inner comment */
*/
```

as nested comments.

---

# Whitespace Handling

Whitespace characters such as:

* spaces
* tabs
* newlines

are used to separate lexical elements but are not returned as tokens.

For example:

```c
int     x     =     10;
```

and:

```c
int x = 10;
```

produce the same meaningful token sequence.

Line numbers are nevertheless maintained so that tokens and errors can be associated with their original source locations.

---

# Lexical Error Detection

A major component of the project is lexical error detection.

The lexer reports malformed lexical constructs to:

```text
lexicalErrors.txt
```

Each error contains the corresponding source line number and a description of the problem.

## Invalid Identifiers

For example:

```text
9value
```

is not a valid identifier because an identifier cannot begin with a digit.

The lexer reports this as an invalid identifier.

---

## Unrecognized Characters

Characters that are not part of the supported tinyC lexical specification are reported.

Examples:

```text
@
$
```

may result in errors such as:

```text
Lexical Error at line 10: Unrecognized character '@'
```

---

## Unterminated String Literals

A string beginning with `"` must eventually contain a matching closing `"`.

For example:

```c
"Hello World
```

is an unterminated string literal.

---

## Unterminated Character Constants

Similarly, character constants must contain the appropriate closing single quote.

An incomplete character literal is reported as a lexical error.

---

## Unterminated Multi-Line Comments

A multi-line comment beginning with:

```text
/*
```

must eventually be terminated using:

```text
*/
```

If the end of the input is reached before the closing delimiter, the lexer reports an unterminated multi-line comment.

---

# Symbol Table

The lexer maintains a symbol table containing **unique identifiers and literals** encountered during scanning.

Keywords and punctuators/operators are not inserted into the symbol table.

Each symbol-table entry contains:

| Field      | Description                        |
| ---------- | ---------------------------------- |
| No.        | Unique index of the entry          |
| Lexeme     | Actual source text                 |
| Type       | Lexical category                   |
| First Line | First line where the lexeme occurs |

Example:

```text
No.   Lexeme       Type               First Line
1     main         Identifier         1
2     count        Identifier         3
3     25           Integer Constant   3
4     2.5e2        Float Constant     4
5     "Hello\n"    String Literal     6
```

## Duplicate Handling

If the same identifier or literal occurs multiple times, it is stored only once.

For example:

```c
int count = 10;
count = count + 10;
```

The identifier:

```text
count
```

should have a single entry in the symbol table.

This allows the symbol table to represent unique lexical entities rather than every occurrence.

---

# Token Stream

Every valid lexical element recognized by the lexer is written to:

```text
tokens.txt
```

Each token contains:

1. line number
2. token category
3. lexeme

Example:

```text
Line 1 <KEYWORD, int>
Line 1 <IDENTIFIER, main>
Line 1 <PUNCTUATOR, (>
Line 1 <PUNCTUATOR, )>
Line 1 <IDENTIFIER, count>
Line 1 <ASSIGN_OP, =>
Line 1 <INTEGER_CONSTANT, 25>
```

This output provides a sequential representation of the lexical structure of the source program.

---

# Project Architecture

The project follows a simple compiler-front-end architecture:

```text
                 tinyC Source File
                        │
                        ▼
                ┌───────────────┐
                │  Flex Lexer   │
                │   lexer.l     │
                └───────┬───────┘
                        │
                        ▼
                 Lexical Analysis
                        │
          ┌─────────────┼─────────────┐
          │             │             │
          ▼             ▼             ▼
     Token Stream   Symbol Table   Error Detection
          │             │             │
          ▼             ▼             ▼
     tokens.txt     symTable.txt   lexicalErrors.txt
```

The driver program initializes the required output files and invokes the generated `yylex()` function.

The Flex specification itself does not contain `main()`.

This separation keeps the lexical analyzer independent from the program that drives it.

---

# Project Structure

The repository is organized as follows:

```text
tinyC-lexical-analyzer/
│
├── lexer.l
├── driver.c
├── tester.c
├── Makefile
├── README.md
├── .gitignore
│
└── results/
    ├── tokens.txt
    ├── symTable.txt
    └── lexicalErrors.txt
```

## File Descriptions

### `lexer.l`

The main Flex specification.

It contains the regular-expression patterns and corresponding actions required to recognize tinyC lexical elements.

---

### `driver.c`

The C driver program responsible for:

* initializing the input stream
* opening output files
* invoking `yylex()`
* generating the symbol table
* closing output files
* displaying completion information

The driver is intentionally kept separate from the Flex specification.

---

### `tester.c`

A comprehensive test source file containing both valid and invalid lexical constructs.

It is used to verify:

* keywords
* identifiers
* numbers
* floating-point values
* exponent notation
* character constants
* strings
* escape sequences
* operators
* comments
* duplicate symbols
* lexical errors

---

### `Makefile`

Automates the build process.

Instead of manually running Flex and GCC commands, the project can be built using:

```bash
make
```

---

### `tokens.txt`

Generated token stream.

It contains the tokens recognized from the input source file.

---

### `symTable.txt`

Generated symbol table.

It contains unique identifiers and literals along with their lexical types and first occurrence line numbers.

---

### `lexicalErrors.txt`

Generated lexical error report.

It contains errors detected while scanning the input source.

---

# Requirements

To build and run the project, the following tools are required:

* **Flex**
* **GCC**
* **GNU Make**

A Unix-like environment such as Linux, WSL, or Git Bash can be used.

On Windows, the project can also be built using a suitable GCC/Flex environment such as MinGW/MSYS2.

---

# Building the Project

Clone the repository:

```bash
git clone https://github.com/<your-username>/tinyC-lexical-analyzer.git
```

Move into the project directory:

```bash
cd tinyC-lexical-analyzer
```

Then build the lexer:

```bash
make
```

The Makefile invokes Flex to generate the lexer source and then compiles the generated source together with the driver program.

---

# Running the Lexer

After compilation, provide the source program through standard input.

For Linux/macOS/Git Bash:

```bash
./driver < tester.c
```

On Windows:

```bash
driver.exe < tester.c
```

The lexer processes the complete input and generates:

```text
tokens.txt
symTable.txt
lexicalErrors.txt
```

---

# Generated Output

After execution, the project produces three primary output files.

```text
tokens.txt
symTable.txt
lexicalErrors.txt
```

## `tokens.txt`

Contains the complete token stream.

## `symTable.txt`

Contains unique identifiers and literals.

## `lexicalErrors.txt`

Contains lexical errors detected during scanning.

The driver program also prints a completion message indicating where each output has been written.

---

# Testing

The project includes a dedicated test source file containing a wide variety of lexical constructs.

The test input covers:

### Keywords

```c
int
float
char
return
while
for
if
else
struct
```

### Identifiers

```c
count
price
value
student_name
```

### Integer Constants

```c
10
25
100
```

### Floating-Point Constants

```c
25.5
.75
6.
```

### Scientific Notation

```c
1.25e3
4E-2
10e5
2E+3
```

### Character Constants

```c
'x'
'\n'
'\t'
'\\'
```

### String Literals

```c
"Hello\nWorld"
"Compiler\tLab"
```

### Assignment Operators

```c
=
+=
-=
*=
/=
%=
```

### Increment and Decrement

```c
++
--
```

### Relational Operators

```c
==
!=
<=
>=
```

### Logical Operators

```c
&&
||
```

### Bitwise Operators

```c
&
|
^
~
<<
>>
```

### Compound Bitwise Assignment Operators

```c
<<=
>>=
&=
^=
|=
```

### Pointer/Structure Operator

```c
->
```

### Comments

```c
// single-line comment
```

and:

```c
/*
   multi-line comment
*/
```

### Invalid Inputs

The test file also contains malformed lexical constructs to verify error reporting.

---

# Example

Consider the following tinyC input:

```c
int main()
{
    int count = 25;
    count += 10;
    return count;
}
```

The lexer identifies elements such as:

```text
Line 1 <KEYWORD, int>
Line 1 <IDENTIFIER, main>
Line 1 <PUNCTUATOR, (>
Line 1 <PUNCTUATOR, )>
Line 1 <PUNCTUATOR, {>

Line 3 <KEYWORD, int>
Line 3 <IDENTIFIER, count>
Line 3 <ASSIGN_OP, =>
Line 3 <INTEGER_CONSTANT, 25>
Line 3 <PUNCTUATOR, ;>

Line 4 <IDENTIFIER, count>
Line 4 <COMPOUND_ASSIGNMENT, +=>
Line 4 <INTEGER_CONSTANT, 10>
Line 4 <PUNCTUATOR, ;>

Line 5 <KEYWORD, return>
Line 5 <IDENTIFIER, count>
Line 5 <PUNCTUATOR, ;>

Line 6 <PUNCTUATOR, }>
```

The symbol table would contain unique entries such as:

```text
main
count
25
10
```

while keywords and punctuators would not be inserted.

---

# Design Details

## Regular Expressions

Flex regular expressions are used to describe lexical patterns.

For example, the lexer can define patterns for:

* identifiers
* digits
* floating-point constants
* character constants
* string literals
* operators
* comments

Flex then generates a scanner capable of matching these patterns against the source input.

---

## Lexeme Extraction

The matched text of a lexical element is available through Flex's:

```c
yytext
```

The length of the matched lexeme can be obtained through:

```c
yyleng
```

These values are used when processing recognized tokens and maintaining the symbol table.

---

## Line Number Tracking

Line numbers are maintained during lexical analysis so that tokens and lexical errors can be associated with their source locations.

This makes generated files such as:

```text
tokens.txt
```

and:

```text
lexicalErrors.txt
```

more useful when debugging the input program.

---

# Longest-Match Rule

One important aspect of lexical analysis is correctly handling operators that share prefixes.

For example:

```text
=
==
<
<=
>
>=
+
++
+=
-
--
-=
->
<
<<
<<=
>
>>
>>=
```

The lexer must recognize the longest valid sequence.

For example:

```c
a += 10;
```

should recognize:

```text
+=
```

as one compound operator rather than two separate tokens:

```text
+
=
```

Similarly:

```c
a <<= 2;
```

should recognize:

```text
<<=
```

as a single operator.

Flex's matching behavior is used to implement this longest-match requirement.

---

# Error Recovery

The lexer is designed to continue scanning after recoverable lexical errors whenever possible.

For example, if an invalid character is encountered:

```c
int x = 10 @ 20;
```

the lexer can report the invalid `@` while continuing to analyze the remaining input.

This is important because a lexer that stops after the first error provides limited diagnostic information.

Instead, the error output can contain multiple lexical errors from a single source file.

---

# Scope and Limitations

This project intentionally focuses on **lexical analysis only**.

It does not perform:

* syntax analysis
* parsing
* grammar validation
* semantic analysis
* type checking
* scope resolution
* intermediate-code generation
* optimization
* machine-code generation

For example, the lexer may successfully recognize the tokens in:

```c
int = + ;
```

even though the statement is syntactically meaningless.

That is expected.

The responsibility of the lexer is to identify valid lexical elements, not to determine whether those elements form a valid program.

Syntax and grammar analysis belong to later stages of the compiler pipeline.

---

# Compiler Front-End Context

The project represents the lexical-analysis stage of a compiler.

A simplified compiler pipeline is:

```text
Source Code
    │
    ▼
┌───────────────┐
│ Lexical       │
│ Analysis      │
└───────┬───────┘
        │
        ▼
     Tokens
        │
        ▼
┌───────────────┐
│ Syntax        │
│ Analysis      │
└───────┬───────┘
        │
        ▼
┌───────────────┐
│ Semantic      │
│ Analysis      │
└───────┬───────┘
        │
        ▼
 Intermediate
 Representation
        │
        ▼
   Optimization
        │
        ▼
 Code Generation
```

This repository focuses specifically on the first stage:

> **Lexical Analysis**

---

# Why Flex?

Flex is particularly well suited for lexical analysis because it allows lexical rules to be expressed using regular expressions and associates actions with matched patterns.

Instead of manually implementing a character-by-character scanner, the developer describes patterns such as:

```text
identifier
integer
float
string
character
operator
comment
```

and Flex generates the scanner implementation.

This makes the lexical specification easier to maintain and closely aligned with the formal lexical grammar.

---

# Technologies Used

| Technology | Purpose                                      |
| ---------- | -------------------------------------------- |
| C          | Driver program and supporting implementation |
| Flex       | Lexical analyzer generation                  |
| GCC        | Compilation                                  |
| GNU Make   | Build automation                             |
| Git        | Version control                              |
| GitHub     | Source-code hosting                          |

---

# Future Extensions

The lexer can serve as the foundation for subsequent compiler phases.

Possible future extensions include:

### Syntax Analysis

Build a parser for the tinyC grammar and construct a parse tree or abstract syntax tree.

### Semantic Analysis

Add:

* type checking
* scope management
* declaration checking
* expression validation

### Intermediate Representation

Generate an intermediate representation from the parsed source program.

### Symbol Table Enhancement

The current symbol table can eventually be extended with semantic information such as:

* data type
* scope
* storage class
* declaration location
* function parameters
* array dimensions

### Complete Compiler Pipeline

The project can eventually evolve into:

```text
tinyC Source
     │
     ▼
 Lexical Analyzer
     │
     ▼
    Tokens
     │
     ▼
    Parser
     │
     ▼
   AST / Parse Tree
     │
     ▼
Semantic Analyzer
     │
     ▼
Intermediate Code
     │
     ▼
 Optimization
     │
     ▼
Target Code
```

---

# References

The lexical conventions used as the basis for tinyC are derived from the C99 language specification:

**ISO/IEC 9899:1999 (E) — Programming Languages — C**

The project uses only a selected subset of the lexical specification rather than attempting to implement the complete C99 language.

Additional reference material:

* [Flex Manual](https://westes.github.io/flex/manual/)
* [ISO/IEC 9899:1999 — C Standard](https://www.dii.uchile.cl/~daespino/files/Iso_C_1999_definition.pdf)

---

# Author

**Mayank Sinha Ray**

B.Tech — Computer Science and Engineering
IIIT Kalyani

---

## License

This project is intended primarily for educational and learning purposes as a study of lexical analysis, regular expressions, Flex, and the compiler front-end pipeline.
