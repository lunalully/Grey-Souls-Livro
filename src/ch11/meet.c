/*
 * meet.c — programa vulnerável do Capítulo 2 (Lab 2-5) e alvo do Lab 11-1.
 *
 * Modo 32 bits (como no capítulo):
 *   gcc -m32 -fno-stack-protector -z execstack -no-pie -o meet meet.c
 *
 * Modo 64 bits (para máquinas sem gcc-multilib):
 *   gcc -fno-stack-protector -z execstack -no-pie -o meet meet.c
 *   O offset até o RIP muda (o buffer tem 400 bytes; confira com pattern).
 *
 * Aviso: o programa executa strcpy() sem checagem de tamanho. Rode apenas em
 * máquina virtual isolada.
 */
/*
  * greet.c
  * 32-bit Linux -fno-stack-protector
  *  Daniel B. Cid, 2004
  */
 #include <stdio.h>
 #include <string.h>
 #include <stdlib.h>
 
 void greeting(char *temp1, char *temp2) {
     char name[400];             /* variável string que guarda o nome */
     strcpy(name, temp2);        /* copia o argumento na variável local */
     printf("Hello %s %s\n", temp1, name); /* imprime a saudação */
 }
 
 int main(int argc, char *argv[]) {
     greeting(argv[1], argv[2]);
     printf("Bye %s %s\n", argv[1], argv[2]);
     return 0;
 }
