; hello.asm — versão original de 32 bits do Lab 2-8 (int 0x80)
; Montagem: nasm -f elf32 hello.asm && ld -m elf_i386 -s -o hello hello.o
section .data
msg db "Hello, haxor!", 0xa
len equ $ - msg
section .text
    global _start
_start:
    mov     edx, len        ; tamanho da mensagem
    mov     ecx, msg        ; ponteiro para a mensagem
    mov     ebx, 1          ; fd = stdout
    mov     eax, 4          ; sys_write (32 bits)
    int     0x80
    mov     ebx, 0          ; código de saída
    mov     eax, 1          ; sys_exit (32 bits)
    int     0x80
