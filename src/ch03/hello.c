/* hello.c — primeiro programa dos laboratórios de ferramentas Linux (cap. 3).
 *
 * Compile com símbolos para que objdump, nm, readelf e patchelf tenham
 * o que mostrar:
 *   gcc -g -o hello hello.c
 */
#include <stdio.h>

int main(void) {
    printf("Hello, Grey Souls!\n");
    return 0;
}
