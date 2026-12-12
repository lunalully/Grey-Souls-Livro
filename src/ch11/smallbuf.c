/*
 * smallbuf.c — Lab 11-5: buffer de apenas 10 bytes.
 *
 * Compilação: gcc -m32 -fno-stack-protector -z execstack -no-pie -o smallbuf smallbuf.c
 */
#include <stdio.h>
#include <string.h>

void greet(char *name) {
    char buf[10];
    strcpy(buf, name);
    printf("Hello %s\n", buf);
}

int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "uso: %s <nome>\n", argv[0]);
        return 1;
    }
    greet(argv[1]);
    return 0;
}