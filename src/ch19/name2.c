/*
 * name2.c — versão "patchada" de name.c (cap. 19, patch diffing).
 *
 * A diferença funcional é a comparação com memcmp() de 5 bytes exatos em
 * vez de strncmp() com o prefixo "admin". O objetivo do laboratório é
 * localizar essa diferença no binário com o BinDiff/binabsdiff, não
 * executá-la.
 */
#include <stdio.h>
#include <string.h>

int main(int argc, char **argv) {
    char input[64];

    printf("Digite seu nome: ");
    if (fgets(input, sizeof(input), stdin) == NULL) {
        return 1;
    }
    if (memcmp(input, "admin", 5) == 0) {
        printf("Olá, %s (administrador)\n", input);
    } else {
        printf("Olá, %s\n", input);
    }
    return 0;
}