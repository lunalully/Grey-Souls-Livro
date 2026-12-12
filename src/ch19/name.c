/*
 * name.c — Lab 1 do repositório do laboratório (cap. 19, patch diffing).
 *
 * Aceita um nome e mostra uma saudação. `name2.c` é a versão "patchada":
 * compara os bytes com memcmp() e só então imprime.
 *
 * Compilação (para o diff, mantenha nomes e sem otimização):
 *   gcc -O0 -g -o name  name.c
 *   gcc -O0 -g -o name2 name2.c
 *
 * Os binários `name` e `name2` devem ser copiados para C:\grey-souls-lab\app_diff
 * na máquina Windows onde o IDA/BinDiff roda.
 */
#include <stdio.h>
#include <string.h>

int main(int argc, char **argv) {
    char input[64];

    printf("Digite seu nome: ");
    if (fgets(input, sizeof(input), stdin) == NULL) {
        return 1;
    }
    if (strncmp(input, "admin", 5) == 0) {
        printf("Olá, %s (administrador)\n", input);
    } else {
        printf("Olá, %s\n", input);
    }
    return 0;
}