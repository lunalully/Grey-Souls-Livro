/* fmt_str.c — Lab 2-1. Compilação: gcc -Wall -o fmt_str fmt_str.c */
#include <stdio.h>

int main(void) {
    double x = 23.5644;
    printf("The value of x is %5.2f\n", x);
    printf("The value of x is %4.1f\n", x);

    return 0;
}