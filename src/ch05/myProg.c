/*
 * myProg — binário-alvo do Capítulo 5 (IDA Pro).
 *
 * Uso:
 *   ./myProg                 -> termina sem argumentos
 *   ./myProg "<texto>"       -> copia o texto (sem limite) para um buffer de 0x40 bytes
 *
 * A função func1() é intencionalmente vulnerável (strcpy sem checagem de
 * tamanho). Ela existe apenas para os laboratórios de depuração do livro.
 * Compile com -fno-stack-protector e -z execstack para reproduzir o crash
 * do texto; no Kali atual, o canário precisa ser removido (-fno-stack-protector).
 *
 * Compilação sugerida no Kali 64 bits:
 *   gcc -O0 -fno-stack-protector -z execstack -no-pie myProg.c -o myProg
 */
#include <stdio.h>
#include <string.h>

void func1(const char *src) {
    char dest[0x40];
    strcpy(dest, src);
    printf("You entered %s\n", dest);
}

int main(int argc, char **argv) {
    if (argc < 2) {
        return 0;
    }
    func1(argv[1]);
    return 0;
}
