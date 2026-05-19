compiler = gcc 

to compile using these command :
	bison -d term_project.y
	flex term_project.l
	gcc lex.yy.c term_project.tab.c -o dead_code_eliminator

executable file name : dead_code_eliminator

run command with input file :
 	./dead_code_eliminator < input.txt

clean command :
	rm dead_code_eliminator lex.yy.c term_project.tab.c term_project.tab.h