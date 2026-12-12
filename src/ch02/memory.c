/*
 * memory.c — Lab 2-7. Compilação (com -g para o gdb): gcc -g -o memory memory.c
 *
 * Observação: o exemplo didático original usa void main() e strncpy() sem
 * terminar a string em NUL; aqui as duas coisas foram corrigidas.
 */
#include <stdlib.h>
#include <string.h>

int _index = 5;              /* .data (inicializado) */
char *str;                   /* .bss  (ponteiro não inicializado) */
int nothing;                 /* .bss  (inteiro não inicializado) */

void funct1(int c) {
    int i = c;               /* stack */
    str = (char *)malloc(10 * sizeof(char));   /* heap */
    strncpy(str, "abcde", 9);                  /* 9 bytes: cabe o NUL */
    str[9] = '\0';
}

int main(void) {
    funct1(1);
    free(str);
    return 0;
}
