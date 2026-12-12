# Capítulo 3 — Ferramentas de desenvolvimento de exploits em Linux

## Arquivos

| Arquivo | Lab | Uso |
| --- | --- | --- |
| `hello.c` | 3-1 a 3-10 | Programa de referência para `ldd`, `objdump`, `strace`, `ltrace`, `checksec`, `patchelf`, `one_gadget`, Ropper e pwntools. |
| `leak-bof.c` | 3-11 | Servidor local que lê sem limite em um buffer de 64 bytes (32 bits). |
| `heapme_demo.c` | 3-12 | Padrão de `malloc`/`free` e use-after-free para o HeapME. |
| `exploit_leak_srop.py` | 3-11 | Script de referência do instrutor para o formato leak + ROP + SROP. |

## Compilação

```bash
sudo apt install gcc gcc-multilib nasm python3-pip
python3 -m pip install pwntools

gcc -g -o hello hello.c
gcc -m32 -fno-stack-protector -no-pie -o leak-bof leak-bof.c
gcc -g -o heapme_demo heapme_demo.c
```

O suporte a 32 bits (`gcc-multilib`) é necessário para `leak-bof` e para o
formato do exploit do capítulo.

## Lab 3-11 (formato)

1. Rode o alvo: `./leak-bof`.
2. O offset na versão i386 é 64 (buffer) + 4 (saved EBP).
3. O exploit de referência mostra o estágio 1 (leak pela GOT) e a montagem do
   frame de SROP; o alvo de demonstração não mantém a conexão para o segundo
   estágio, por isso a cadeia completa exige adaptar as linhas marcadas com
   TODO ao seu próprio alvo.

## Lab 3-12 (HeapME)

```bash
gdb ./heapme_demo
(gdb) start
(gdb) heap-analysis-helper
(gdb) heapme init https://heapme.f2tc.com/ <id> <key>
(gdb) heapme watch malloc
(gdb) heapme watch free
(gdb) c
```

O servidor do HeapME pode estar indisponível; nesse caso, use `heap bins` e
`heap chunks` do Gef para observar os mesmos estados localmente.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| `cannot find -lgcc` ao usar `-m32` | falta `gcc-multilib` | `sudo apt install gcc-multilib` |
| `pwn` não encontrado | pwntools ausente | `python3 -m pip install pwntools` |
| Heapme sem visualização web | servidor fora do ar | use os comandos do Gef |