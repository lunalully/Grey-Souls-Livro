; hello64.asm — versão correta de 64 bits (syscall, não int 0x80)
; Montagem: nasm -f elf64 hello64.asm && ld -s -o hello64 hello64.o
section .data
    msg db "Hello, haxor!", 0xa
    len equ $ - msg
section .text
    global _start
_start:
    mov     rax, 1          ; sys_write = 1 em x86-64
    mov     rdi, 1          ; fd = stdout
    mov     rsi, msg        ; buffer
    mov     rdx, len        ; tamanho
    syscall
    mov     rax, 60         ; sys_exit = 60
    xor     rdi, rdi        ; código de saída = 0
    syscall
