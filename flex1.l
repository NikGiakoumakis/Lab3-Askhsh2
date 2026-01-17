%option noyywrap

%{
#include <stdio.h>
#include <stdlib.h>



struct yyfilebuffer {
	YY_BUFFER_STATE bs;
	struct yyfilebuffer *prev;
	FILE *f;
	char* filename;

};

struct yyfilebuffer *cur = NULL;
FILE* outfile = NULL;

struct yyfilebuffer *newfile(char *filename);
struct yyfilebuffer *popfile();

%}
%x INCLUDE


%%

^"#include" {BEGIN(INCLUDE);}
<INCLUDE>[ \t]+  { /*ignore whitespace*/ ;}
<INCLUDE>[<"][^>"]+[>"] {
	char* start = yytext + 1; /*Skip the first character (< or ")*/
	char* end = yytext + yyleng - 1; /*Point to the last character (> or ")*/
	*end = '\0'; /*Null-terminate the string*/
	printf("Found library name: %s\n", start);
	newfile(start); /*Open the included file*/
	BEGIN(INITIAL);
	}





<<EOF>> {
	if(popfile() == NULL) { /*If no previous file, end of all files*/
		return 0;
	}
  }
  .|\n  { /*Match any character including newline*/
	  if(outfile) {
		  fprintf(outfile, "%s", yytext); /*Write to output file*/
	  } 
  }


%%
struct yyfilebuffer *newfile(char* filename) {
	
	struct yyfilebuffer *fb = (struct yyfilebuffer *)malloc(sizeof(struct yyfilebuffer)); /*Malloc of memory for new file buffer*/
	fb -> f = fopen(filename, "r"); /*Open the file*/
	if(!fb->f){ 
		perror("fopen error");
		exit(1);
	}


	fb->bs = yy_create_buffer(fb -> f, YY_BUF_SIZE); /*Create a new buffer for the file*/
	fb -> prev = cur; /*Link to previous buffer*/
	fb -> filename = filename; /*Store filename*/
	yy_switch_to_buffer(fb->bs); /*Switch to the new buffer*/
	cur = fb; /*Update current buffer pointer*/
	return fb;	
	}

struct yyfilebuffer *popfile(){
	struct yyfilebuffer *prev = cur -> prev; /*Get previous buffer*/

	fclose(cur -> f); /*Close current file*/
	yy_delete_buffer(cur -> bs); /*Delete current buffer*/
	free(cur); /*Free memory*/
	cur = prev; /*Update current buffer pointer*/
	if(cur){
		yy_switch_to_buffer(cur -> bs); /*Switch to previous buffer if exists*/
	}
	return cur;
}
		



void main(int argc, char **argv){
	FILE* f;
	if(argc < 3) {
	printf("\nUsage yybufferstate <filenamein> <filenameout");
	exit(1);
	} else {
		newfile(argv[1]); /*Open input file*/
		outfile = fopen (argv[2], "w"); /*Open output file*/
		if(!outfile){
			perror("fopen error");
			exit(1);
		}
	}
		yylex();
}