#include <stdio.h>

extern FILE *yyin;
extern FILE *out;
extern FILE *errorOut;

int yylex(void);

void writeSymbolTable(FILE *symOut);

int main(void)
{
    FILE *symOut;

    yyin = stdin;

    out = fopen("tokens.txt", "w");
    symOut = fopen("symTable.txt", "w");
    errorOut = fopen("lexicalErrors.txt", "w");

    if (!out)
    {
        printf("Error: cannot create tokens.txt\n");
        return 1;
    }

    if (!symOut)
    {
        printf("Error: cannot create symTable.txt\n");
        fclose(out);
        return 1;
    }

    if (!errorOut)
    {
        printf("Error: cannot create lexicalErrors.txt\n");
        fclose(out);
        fclose(symOut);
        return 1;
    }

    
    yylex();

    writeSymbolTable(symOut);

    fclose(out);
    fclose(symOut);
    fclose(errorOut);

    printf("Lexical analysis completed.\n");
    printf("Tokens written to tokens.txt\n");
    printf("Symbol table written to symTable.txt\n");
    printf("Lexical errors written to lexicalErrors.txt\n");

    return 0;
}
