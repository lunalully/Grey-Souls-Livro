/* meet.c — Lab 2-5 / alvo do Lab 11-1 (programa vulnerável por design). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void greeting(char *temp1, char *temp2) {
    char name[400];
    strcpy(name, temp2);                /* sem checagem de tamanho */
    printf("Hello %s %s\n", temp1, name);
}

int main(int argc, char *argv[]) {
    if (argc < 3) {
        fprintf(stderr, "uso: %s <saudacao> <nome>\n", argv[0]);
        return 1;
    }
    greeting(argv[1], argv[2]);
    printf("Bye %s %s\n", argv[1], argv[2]);
    return 0;
}