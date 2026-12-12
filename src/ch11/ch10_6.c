/*
 * ch10_6.c — servidor de rede vulnerável do Laboratório 11-6.
 *
 * Comportamento:
 *   ./ch10_6 [porta]        (padrão 5555, escuta em 127.0.0.1)
 *
 * O servidor aceita uma conexão, faz fork, pede um "Username" e copia a
 * linha recebida em um buffer de 256 bytes com strcpy() — sem checagem de
 * tamanho. Essa é a vulnerabilidade explorada no capítulo.
 *
 * Compilação (32 bits, como no capítulo):
 *   gcc -m32 -fno-stack-protector -z execstack -no-pie -o ch10_6 ch10_6.c
 *
 * Compilação em 64 bits (para máquinas sem gcc-multilib):
 *   gcc -fno-stack-protector -z execstack -no-pie -o ch10_6 ch10_6.c
 *
 * Aviso: execute apenas em máquina virtual isolada, com a porta fechada
 * para o mundo externo.
 */
#include <arpa/inet.h>
#include <netinet/in.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <unistd.h>

#define DEFAULT_PORT 5555
#define LINE_SIZE 512

static void handle_client(int fd) {
    char username[256];
    char line[LINE_SIZE];
    ssize_t n;

    write(fd, "Username: ", 10);
    n = read(fd, line, sizeof(line) - 1);
    if (n <= 0) {
        close(fd);
        return;
    }
    line[n] = '\0';
    /* VULNERÁVEL por design: não verifica o tamanho da linha. */
    strcpy(username, line);
    dprintf(fd, "Hello, %s", username);
    close(fd);
}

int main(int argc, char **argv) {
    int port = (argc > 1) ? atoi(argv[1]) : DEFAULT_PORT;
    int srv, cli;
    struct sockaddr_in addr;
    socklen_t len = sizeof(addr);

    /* SIGCHLD precisa ser tratado para o depurador ver o fork; o capítulo
     * pede "set follow-fork-mode child" no gdb. */
    signal(SIGCHLD, SIG_DFL);
    srv = socket(AF_INET, SOCK_STREAM, 0);
    if (srv < 0) {
        perror("socket");
        return 1;
    }
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    addr.sin_port = htons((unsigned short)port);
    if (bind(srv, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        perror("bind");
        return 1;
    }
    if (listen(srv, 8) < 0) {
        perror("listen");
        return 1;
    }
    printf("ch10_6 escutando em 127.0.0.1:%d\n", port);
    for (;;) {
        cli = accept(srv, (struct sockaddr *)&addr, &len);
        if (cli < 0) {
            continue;
        }
        if (fork() == 0) {
            close(srv);
            handle_client(cli);
            _exit(0);
        }
        close(cli);
    }
    return 0;
}