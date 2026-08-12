%{
#include <stdio.h>
#include <string.h>

extern FILE *yyin;
FILE *out;
FILE *errorOut ;

typedef struct
{
    int index;
    char lexeme[100];
    char type[30];
    int firstLine;
} Symbol;

Symbol symbolTable[100];
int symbolCount = 0;
int commentStartLine;
int stringStartLine;
int charStartLine;

void addSymbol(char *lexeme, char *type) {
    int i ;
    
    for(i = 0 ; i < symbolCount ; i ++)
    {
    	if(!strcmp(symbolTable[i].lexeme, lexeme))
    	   return ;
    }
    
    symbolTable[symbolCount].index = symbolCount + 1;

    strcpy(symbolTable[symbolCount].lexeme, lexeme);
    strcpy(symbolTable[symbolCount].type, type);

    symbolTable[symbolCount].firstLine = yylineno;

    symbolCount++;
}

void writeToken(char *category , char *lexeme)
	{
	fprintf(out,"Line %d <%s, %s>\n",yylineno,category,lexeme);
	}

void writeError(const char *message)
{
    fprintf(errorOut,"Lexical Error at line %d: %s\n",yylineno,message);
}
	
void writeSymbolTable(FILE *symOut)
{
    int i;

    fprintf(symOut, "No.\tLexeme\t\tType\t\t\tFirst Line\n");
    fprintf(symOut, "------------------------------------------------------------\n");

    for (i = 0; i < symbolCount; i++)
    {
        fprintf(symOut, "%d\t%-20s\t%-20s\t%d\n",
                symbolTable[i].index,
                symbolTable[i].lexeme,
                symbolTable[i].type,
                symbolTable[i].firstLine);
    }
}

%}

%option noyywrap
%option yylineno

%x COMMENT_STATE

KEYWORD         auto|enum|restrict|unsigned|break|extern|return|void|case|float|short|volatile|char|for|signed|while|const|goto|sizeof|Bool|continue|if|static|Complex|default|inline|struct|Imaginary|do|int|switch|double|long|typedef|else|register|union
ID          [a-zA-Z_][a-zA-Z0-9_]*
DIGIT           [0-9]
DIGIT_SEQUENCE   {DIGIT}+
EXPONENT        [eE][+-]?{DIGIT_SEQUENCE}

FLOAT           (({DIGIT_SEQUENCE}\.{DIGIT_SEQUENCE}?|\.{DIGIT_SEQUENCE}){EXPONENT}?|{DIGIT_SEQUENCE}{EXPONENT})
INTEGER         {DIGIT_SEQUENCE}
STRING      \"([^\\\"\n]|\\.)*\"
CHARACTER       \'([^\'\\\n]|\\[abfnrtv\'"?\\])\'

%%

^#.*                        ;
"//".*                      ;

"/*" {
    commentStartLine = yylineno;
    BEGIN(COMMENT_STATE);
}


<COMMENT_STATE>"*/" {
    BEGIN(INITIAL);
}

<COMMENT_STATE><<EOF>> {
    fprintf(errorOut,"Lexical Error at line %d: Unterminated multi-line comment\n",commentStartLine);
    return 0;
}


[0-9][a-zA-Z_][a-zA-Z0-9_]* {
    fprintf(errorOut,
            "Lexical Error at line %d: Invalid identifier '%s'\n",
            yylineno,
            yytext);
}

{KEYWORD} {
     writeToken("KEYWORD", yytext);
}

{ID} {
    writeToken("IDENTIFIER", yytext);
    addSymbol(yytext , "Identifier");
}

{FLOAT} {
    writeToken("FLOAT_CONSTANT", yytext);
    addSymbol(yytext , "Float Constant");
}

{INTEGER} {
    writeToken("INTEGER_CONSTANT", yytext);
    addSymbol(yytext,"Integer Constant");
}


\'([^\'\\\n]|\\.)*\n {
    fprintf(errorOut,
            "Lexical Error at line %d: Unterminated character constant\n",
            yylineno - 1);
}

{CHARACTER} {
     writeToken("CHARACTER_CONSTANT", yytext);
     addSymbol(yytext , "Character Constant");
}
	
	
\"([^\\\"\n]|\\.)*\n {
    fprintf(errorOut,
            "Lexical Error at line %d: Unterminated string literal\n",
            yylineno - 1);
}

\"([^\\\"\n]|\\.)* {
    fprintf(errorOut,"Lexical Error at line %d: Unterminated string literal\n",yylineno);
    return 0;
}

{STRING} {
     writeToken("STRING_LITERAL", yytext);
     addSymbol(yytext , "String Literal");
}

"<<"|">>"|"<<="|">>="|"=="|"!="|"<="|">="|"++"|"--"|"->"|"+="|"-="|"*="|"/="|"%="|"&="|"^="|"|="|"&&"|"||"|"&"|"*"|"+"|"-"|"~"|"!"|"/"|"%"|"<"|">"|"="|"^"|"|" {
    if (!strcmp(yytext, "="))
    	writeToken("ASSIGN_OP", yytext);
    else
    	writeToken("PUNCTUATOR", yytext);
}

[()\[\]{};,.#,] {
     writeToken("PUNCTUATOR", yytext);
}

[ \t\r\n\f\v]+ {
    /* Ignore whitespace */
}

. {
    fprintf(errorOut,
            "Lexical Error at line %d: Unrecognized character '%s'\n",
            yylineno,
            yytext);
}
%%
