# Capítulo 5 — IDA Pro

## Arquivos

| Arquivo | Uso |
| --- | --- |
| `myProg.c` | Alvo da depuração do capítulo: `main` chama `func1`, que faz `strcpy` em um buffer de 0x40 bytes. |

## Compilação

```bash
gcc -O0 -fno-stack-protector -z execstack -no-pie myProg.c -o myProg
```

- `-O0` mantém o prólogo de `main` (`push rbp`, `mov rbp, rsp`, `sub rsp, ...`),
  reproduzindo o `objdump` mostrado no capítulo.
- `-fno-stack-protector` evita que o canário do Kali atual gere
  `__stack_chk_fail` antes do overflow esperado.
- `-z execstack` permite executar o shellcode na pilha nos labs de execução.

## Uso

```bash
./myProg "texto"          # saudação normal
objdump -M intel -j .text -d ./myProg | grep "<main>:" -A8
gdbserver --once localhost:23946 ./myProg 'python3 -c "print(\"A\"*100)"'   # use aspas simples
```

No IDA, carregue o binário, escolha **Remote GDB Debugger** e conecte ao
`gdbserver` na porta 23946.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| `__stack_chk_fail` em vez de SIGSEGV | canário do compilador | compile com `-fno-stack-protector` |
| gdbserver não conecta | firewall/porta | use `localhost` e a mesma porta no IDA |