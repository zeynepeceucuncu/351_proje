%{
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>
    #include <ctype.h>
    
    // Declarations of functions defined in the lexer file
    extern int yylex();
    extern int yylineno;
    extern char* yytext;
    extern FILE *yyin;

    void yyerror(const char *s);

    int counter=0;

    struct expression_store{
        char *left_side_of_assignment;
        char *first_varb;
        char *operation1;
        char *second_varb;
        int var_is_dead;//ture or false


    };
    struct expression_store expression_array[100];
    int line_counter=0;
    char *array_live_var[100];
    int live_counter=0;

    void exp_store_func(char *lsofa,char *fv, char *op1, char *sv){
        expression_array[line_counter].left_side_of_assignment=lsofa;
        expression_array[line_counter].first_varb=fv;
        expression_array[line_counter].operation1=op1;
        expression_array[line_counter].second_varb=sv;
        expression_array[line_counter].var_is_dead=0;//this will change in tokanization stage

        line_counter++;

    }

    struct expression_store temp_array[100];
    void reverse(){
        
        for(int i=0, j=line_counter-1 ; i<line_counter && j>=0 ; i++,j--){
            temp_array[j]=expression_array[i];

        }
    }
    int is_var_live(char *varname){
        for(int i=0;i<live_counter;i++){
            if(strcmp(array_live_var[i], varname) == 0){
               return 1;
            }
        }
        return 0;

    }
    array_live_var[0]=temp_array[0];
    void add_live_var(char *varname){
        if (varname == NULL) return;

        if (isdigit(varname[0])) return;

        if (is_var_live(varname)) return;

        array_live_var[live_counter] = varname;

        live_counter++;
    }
    void print_live_set(){
        //print live variable array
        printf(" Updated LiveSet \n");
        printf("{ ");
        for(int i=0; i<live_counter; i++){
            printf("%s", array_live_var[i]);
            if(i < live_counter - 1) printf(", ");
        }
        printf(" }");
        printf("\n");
    }


    void remove_live_name(char *varname){
        for(int i=0;i<live_counter;i++){
            if(strcmp(array_live_var[i], varname)==0){
                array_live_var[i] = array_live_var[live_counter - 1];
                live_counter--;
                return;
            }
        }


    }

    void live_var_dedection(){
        for(int i=0; i<line_counter;i++){
            char *variable_to_be_checked=temp_array[i].left_side_of_assignment;
            if(is_var_live(variable_to_be_checked)){
                temp_array[i].var_is_dead = 0;
                remove_live_name(variable_to_be_checked);

                add_live_var(temp_array[i].first_varb);
                if(temp_array[i].second_varb != NULL){
                    add_live_var(temp_array[i].second_varb);
                }
            }
            else{
                temp_array[i].var_is_dead = 1;
            }

            printf("--------------- \n");

            print_live_set();

            printf("--------------- \n");
            for(int step_output=0; step_output<i ;step_output++){
                if(temp_array[step_output].var_is_dead == 0){
                printf("%s = %s", temp_array[step_output].left_side_of_assignment, temp_array[step_output].first_varb);
                if(temp_array[step_output].second_varb != NULL){
                    printf("%s %s", temp_array[step_output].operation1, temp_array[step_output].second_varb);
                }
                printf(";\n");
            }

            }


        }
    }
    void print_result(){
        printf("final output \n");
        for(int i = 0; i < line_counter ; i++){
            if(temp_array[i].var_is_dead == 0){
                printf("%s = %s", temp_array[i].left_side_of_assignment, temp_array[i].first_varb);
                if(temp_array[i].second_varb != NULL){
                    printf("%s %s", temp_array[i].operation1, temp_array[i].second_varb);
                }
                printf(";\n");
            }
        }
    }

    void yyerror(const char *s){
        fprintf(stderr, "error: %s line number: %d\n", s, yylineno);
    }
%}
//for union declaration yylval.str 
%union {
    char *str;  
}

%token <str> variable
%token <str> digit
%token <str> operations
%type <str> operand 

%token assign_symbol EndOfLine BracketsLeft BracketsRight comma

//starting program

%%
program:
    inputs last_line
    {
        reverse();
        live_var_dedection();
        print_result();
    }
    ;
   
inputs:
    //epsilon -> empty
    |inputs assignment
    ;

//for assignment input a = b + 5;
assignment:
    variable assign_symbol operand  EndOfLine
    {
        exp_store_func($1,$3,NULL,NULL);//there are no second operand and operation
    }
    |variable assign_symbol operand operations operand EndOfLine 
    {
        exp_store_func($1,$3,$4,$5);//there are second operand and operation
    }
    ;
last_line:
    only_varb
    ;
//for variable { a, b }
only_varb:
    BracketsLeft var_list BracketsRight 
    {
        if(counter > 5 || counter <1 ) {
            yyerror("there might be at least 1 variable and at most 5 live variables in this list");
        } else {
            printf("live variables number: %d\n", counter);
        }
        counter = 0; //for other expression freshing the counter
    }
    ;
var_list:
    variable { 
        counter = 1 ;
        add_live_var($1);

     }
    | var_list comma variable 
    { 
        counter++; 
        add_live_var($3);
    }
    ;
operand:
    variable
    { 
        $$ = $1; 
    }
    |digit
    { 
        $$ = $1; 
    }
    ;
%%

int main() {
    
    yyparse();
    
    return 0;
}

   