/*
 * vuln.c — servidor vulnerável do Capítulo 12 (Lab 12-1 a 12-5).
 *
 * O programa faz auth() em cada processo filho criado com fork(). O bug é um
 * stack overflow direto em auth(), onde a senha digitada pelo usuário é lida
 * em um buffer e copiada sem checagem de limites para uma variável local.
 *
 * Compilação (Linux x86-64):
 *   gcc vuln.c -o vuln -z noexecstack -no-pie                          (Lab 12-1/12-2)
 *   gcc vuln.c -o vuln -z execstack -no-pie\n *                                                                     (pilha executável)
 *   gcc vuln.c -o vuln -z noexecstack -no-pie -fstack-protector-strong (Lab 12-3)
 *   gcc vuln.c -o vuln -z noexecstack -pie -fPIE -fstack-protector-strong (Lab 12-5)
 *
 * O servidor escuta em 127.0.0.1:5555 e usa o socket cliente no fd 4 — os
 * exploits do capítulo usam esse número nos dup2() da cadeia de ROP.
 *
 * Aviso: executar apenas em rede isolada.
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

#define PORT 5555
#define BUF_SIZE 64

int auth(int fd) {
    char password[BUF_SIZE];
    char msg[128];
    char ok_out[16];
    ssize_t n;

    write(fd, "Password: ", 10);
    /* A leitura usa sizeof(msg) (128 bytes) em um buffer de 64: o overflow
     * acontece ainda na leitura, além da cópia de segurança abaixo. */
    n = read(fd, password, sizeof(msg));
    if (n <= 0) {
        return 0;
    }
    password[n > (ssize_t)sizeof(password) ? sizeof(password) - 1 : n] = '\0';
    if (strcmp(password, "supersecret") == 0) {
        strcpy(ok_out, "Valid Password!\n");
        write(fd, ok_out, strlen(ok_out));
        return 1;
    }
    snprintf(msg, sizeof(msg), "Invalid Password\n");
    write(fd, msg, strlen(msg));
    return 0;
}

int main(void) {
    int srv, cli;
    struct sockaddr_in addr;
    socklen_t len = sizeof(addr);

    signal(SIGCHLD, SIG_IGN);
    srv = socket(AF_INET, SOCK_STREAM, 0);
    if (srv < 0) {
        perror("socket");
        return 1;
    }
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    addr.sin_port = htons(PORT);
    if (bind(srv, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        perror("bind");
        return 1;
    }
    listen(srv, 8);
    printf("vuln escutando em 127.0.0.1:%d\n", PORT);
    fflush(stdout);
    for (;;) {
        cli = accept(srv, (struct sockaddr *)&addr, &len);
        if (cli < 0) {
            continue;
        }
        if (fork() == 0) {
            close(srv);
            auth(cli);
            close(cli);
            _exit(0);
        }
        close(cli);
    }
    return 0;
}