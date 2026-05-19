digit [0-9]
letter [A-Za-z]
assign "=" 
operations [\*\+\-\/\^] 
EndOfLine ";"
BracketsLeft "{" 
BracketsRight "}"
comma ","

%{
	#include <stdio.h>
    #include <string.h>
    #include "term_project.tab.h" 
	
%}

%option noyywrap

%% /* assignment definitions */

{letter}({letter}|{digit})* {
    
    // this was for test printf("Saw an variable: %s\n", yytext);
    yylval.str = strdup(yytext);
    return variable;
}
{assign} {
 
    // this was for test printf("Saw an assign symbol: %s\n", yytext); 
    
    return assign_symbol;
}
{digit}+ {

    // this was for test printf("Saw a digit: %s\n", yytext);
    yylval.str = strdup(yytext);
    return digit;
}
{operations} {

    // this was for test printf("Saw an operation symbol: %s\n", yytext);
    yylval.str = strdup(yytext);
    return operations;

}
{EndOfLine} {
   
    // this was for test printf("Saw a semicolon : %s\n", yytext); 
    return EndOfLine;

}
{BracketsLeft} {
  
    // this was for test printf("Saw a bracket leftn: %s\n", yytext);
    return BracketsLeft;
}
{BracketsRight} {
 
    // this was for test printf("Saw a bracket right: %s\n", yytext);
    return BracketsRight;
}
{comma} {
    // this was for test printf("saw comma: %s\n", yytext);
    return comma;
}
[ \t\n] {
    /* ignore spaces */
}

. {
    // this was for test printf("saw an unknown: %s\n", yytext);
   
}
	
%%

// this was for test
/*
int main() {
    yylex();  
    return 0;
}
*/




