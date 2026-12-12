/* while_ex.c — Lab 2-2. Compilação: gcc -Wall -o while_ex while_ex.c */
#include <stdio.h>

int main(void) {
    int x = 0;
    while (x < 10) {
        printf("x = %d\n", x);
        x++;
    }
    return 0;
}
