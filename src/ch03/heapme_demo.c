/*
 * heapme_demo.c — alvo do Laboratório 3-12 (HeapME).
 *
 * Aloca e libera chunks em um padrão fácil de acompanhar no visualizador
 * de heap do HeapME (chunks pequenos, grande, livre e reutilizado), além de
 * um padrão clássico de use-after-free para o plug-in detectar.
 *
 * Compilação:
 *   gcc -g -o heapme_demo heapme_demo.c
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(void) {
    char *a = malloc(0x20);
    char *b = malloc(0x40);
    char *c = malloc(0x100);
    char *d = malloc(0x20);

    strcpy(a, "chunk A (0x20)");
    memset(b, 0x41, 0x40);
    memset(c, 0x42, 0x100);
    strcpy(d, "chunk D (0x20)");

    free(b);
    free(d);
    free(a);
    free(c);

    /* Chunks liberados: bins observáveis no HeapME/Gef. */
    printf("Heap layout completo; pressione ENTER para continuar.\n");
    fflush(stdout);
    getchar();

    /* Use-after-free didático: escreve em memória já liberada. */
    if (a != NULL) {
        strcpy(a, "depois do free");
    }

    printf("Fim do demo.\n");
    return 0;
}
