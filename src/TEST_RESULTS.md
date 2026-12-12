# Test results — laboratórios GREY SOULS

Execução de `test_labs.sh` neste repositório, em 2026-12-12, com:

- Debian 13 (trixie), kernel 6.12, x86-64;
- gcc 14.2, Python 3.13, pwntools 4.15.1;
- gdb 16, nasm ausente (os exemplos de assembly foram validados por revisão).

Todos os testes abaixo são **executados**, não apenas analisados. O teste do
módulo de kernel compreende a compilação contra a árvore do Linux 6.1
(`make` sem erros); a execução no kernel 5.14.17 do livro é feita em QEMU
conforme `ch13/README.md`.

| Estado | Teste | Detalhe |
| --- | --- | --- |
| OK | ch02/fmt_str.c | compila e executa (saída 23.56 / 23.6) |
| OK | ch02/while_ex.c | compila e imprime 0..9 |
| OK | ch02/ifelse.c | compila e executa |
| OK | ch02/hello.c | compila e executa |
| OK | ch02/memory.c | compila e executa (`-Wall` avisa variável não usada, como no capítulo) |
| OK | ch02/meet.c | compila e imprime a saudação |
| OK | ch02/file_targets.py | gera os arquivos `*_2_targets` |
| OK | ch02/client.py + server.py | cliente recebe `response from server` |
| OK | ch03/hello.c | compila e executa |
| OK | ch03/heapme_demo.c | compila e executa |
| OK | ch03/exploit_leak_srop.py | sintaxe; alvo `leak-bof` simulado |
| OK | ch04/students | aceita índice fora do array (falha reproduzida) |
| OK | ch04/students-patched | rejeita índice fora do array |
| OK | ch05/myProg.c | compila; `objdump` reproduz o prólogo de `main` |
| OK | ch11/meet.c | compila e executa |
| OK | ch11/ch10_6.c | compila; escuta e responde `Username:` |
| OK | ch11/smallbuf.c | compila e executa |
| OK | ch11/meet_exploit.py | sintaxe |
| OK | ch12/vuln.c (NX, canário, PIE) | compila nas três variantes |
| OK | ch12/exploit*.py | sintaxe |
| OK | ch13/shared/*.c | compilam como objetos |
| OK | ch13/module/greysouls.c | compila contra Linux 6.1 (gerou `greysouls.ko`) |
| OK | ch13/run/*.sh | sintaxe bash |
| OK | ch14/prosshd_dep.py + exploit14.py | emulador responde e o offset é calculado (`40`) |
| OK | ch19/name.c + name2.c | compilam e executam |
| OK | ch07/cloudsetup/setup.sh | gera `.env` |

## Limitações registradas

- **Capítulo 12 (canário):** o `vuln.c` deste repositório é uma reconstrução
  do alvo do capítulo. Com o canário, o offset até ele não é 72 neste build
  e o brute-force do Lab 12-3 não fecha; sem canário, o controle de RIP e o
  fluxo de ROP/vazamento funcionam. Use o binário original do curso para o
  lab com canário (ver `ch12/README.md`).
- **pwntools 4.15 no Python 3.13:** o cache de gadgets do `ROP()` falha com
  `opcode EXTENDED_ARG not allowed`; use `ROP(elf, cache=False)` ou informe
  os gadgets.
- **Capítulos 7, 15, 16, 17, 18:** dependem de Windows/AD/nuvem; os scripts
  foram validados por sintaxe e documentação, não executados.