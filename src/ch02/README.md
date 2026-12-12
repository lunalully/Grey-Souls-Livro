# Capítulo 2 — Habilidades de sobrevivência em programação

Programas usados nos Labs 2-1 a 2-18. Tudo roda em Kali Linux (ou Debian)
com `gcc`, `nasm` e Python 3.

```bash
sudo apt install gcc nasm
```

| Arquivo | Lab | Compilação / uso |
| --- | --- | --- |
| `fmt_str.c` | 2-1 | `gcc -o fmt_str fmt_str.c` |
| `while_ex.c` | 2-2 | `gcc -o while_ex while_ex.c` |
| `ifelse.c` | 2-3 | `gcc -o ifelse ifelse.c` |
| `hello.c` | 2-4 | `gcc -o hello hello.c` |
| `meet.c` | 2-5, 2-6 | `gcc -o meet meet.c` (o Lab 2-6 usa `-fno-stack-protector` para o gdb) |
| `memory.c` | 2-7 | `gcc -g -o memory memory.c` |
| `hello.asm` | 2-8 | `nasm -f elf64 hello64.asm` |
| `file_targets.py` + `targets` | 2-17 | `python3 file_targets.py` |
| `client.py` / `server.py` | 2-18 | `python3 server.py` e, em outro terminal, `python3 client.py` |

## Observações que o capítulo também registra

- `hello.asm` original é a versão de 32 bits (`int 0x80`); o arquivo
  `hello64.asm` é a versão correta para 64 bits (`syscall`).
- `memory.c` aqui termina a string com `\0` e libera o heap.
- Em `display`/`memory.c` original, `int i = c;` no exemplo do capítulo é
  usado apenas para ver a variável no `gdb`; o compilador avisa
  `unused variable` com `-Wall` e isso é esperado.
- Para o Lab 2-6, compile com `-fno-stack-protector` e `-z execstack` para
  reproduzir o comportamento do capítulo.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| `nasm: command not found` | NASM ausente | `sudo apt install nasm` |
| `ld` não linka `-m elf_i386` | falta `binutils-multiarch`/suporte i386 | use `hello64.asm` |