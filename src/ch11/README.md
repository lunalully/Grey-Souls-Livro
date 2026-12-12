# Capítulo 11 — Exploits básicos em Linux

## Arquivos

| Arquivo | Lab | Descrição |
| --- | --- | --- |
| `meet.c` | 11-1 a 11-5 | Programa do Capítulo 2 com `strcpy` sem limite (buffer de 400 bytes). |
| `ch10_6.c` | 11-6 | Servidor de rede que copia o "Username" em um buffer de 256 bytes. |
| `meet_exploit.py` | 11-4 | Formato do exploit com pwntools e cálculo de offset. |
| `smallbuf.c` | 11-5 | Buffer de 10 bytes (exploração com pouco espaço). |

## Compilação

```bash
sudo apt install gcc gcc-multilib python3-pip
python3 -m pip install pwntools

gcc -m32 -fno-stack-protector -z execstack -no-pie -o meet meet.c
gcc -m32 -fno-stack-protector -z execstack -no-pie -o ch10_6 ch10_6.c
```

Em máquinas sem `gcc-multilib`, compile em 64 bits (o offset muda; recapture
com o padrão cíclico).

## Execução

```bash
ulimit -c unlimited          # habilita core dumps
./ch10_6 &                   # escuta em 127.0.0.1:5555
python3 meet_exploit.py Offsets
```

## Observações

- `meet.c` em 32 bits: offset até o EIP = 412 bytes (capítulo).
- `ch10_6.c` em 32 bits: offset = 264 bytes (capítulo); no binário compilado
  em 64 bits o offset é diferente, use `cyclic` e `pattern search`.
- Endereços de retorno (`0xffffd418` etc.) são válidos somente com ASLR
  desligado e no binário exato do capítulo.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| exploit falha intermitente | ASLR ligado | `echo 0 > /proc/sys/kernel/randomize_va_space` (e restaure depois) |
| offset errado | compilador/arquitetura diferentes | recalcule com `cyclic` |