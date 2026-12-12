/*
 * leak-bof.c — alvo do Laboratório 3-11 (pwntools + leak + SROP).
 *
 * O servidor aceita uma conexão, chama vuln() — uma leitura sem limite em um
 * buffer de 64 bytes — e mantém a conexão aberta para o segundo estádio. O
 * exploit usa o primeiro overflow para chamar write(1, read@got, 4) e vazar
 * a libc; o segundo estádio entrega um read() controlado e o frame de SROP.
 *
 * Compilação (32 bits, sem canário e sem PIE):
 *   gcc -m32 -fno-stack-protector -no-pie -o leak-bof leak-bof.c
 *
 * O exploit completo está em ch03/exploit_leak_srop.py.
 */
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <string.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>

#define PORT 7777

static void vuln(int fd) {
    char buf[64];
    ssize_t n;
    /* Leitura sem limite: o atacante controla o tamanho do overflow. */
    n = read(fd, buf, 512);
    (void)n;
}

int main(void) {
    int srv, cli;
    struct sockaddr_in addr;
    socklen_t len = sizeof(addr);

    setvbuf(stdout, NULL, _IONBF, 0);
    srv = socket(AF_INET, SOCK_STREAM, 0);
    if (srv < 0) { perror("socket"); return 1; }
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    addr.sin_port = htons(PORT);
    if (bind(srv, (struct sockaddr *)&addr, sizeof(addr)) < 0) { perror("bind"); return 1; }
    if (listen(srv, 1) < 0) { perror("listen"); return 1; }
    cli = accept(srv, (struct sockaddr *)&addr, &len);
    if (cli < 0) { perror("accept"); return 1; }
    printf("Alvo pronto; enviando o payload do estágio 1.\n");
    vuln(cli);
    close(cli);
    close(srv);
    return 0;
}
