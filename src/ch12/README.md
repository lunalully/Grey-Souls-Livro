# Capítulo 12 — Exploits avançados em Linux

## Arquivos

| Arquivo | Lab | Descrição |
| --- | --- | --- |
| `vuln.c` | 12-1 a 12-5 | Servidor TCP (fork por conexão) com overflow em `auth()`. |
| `exploit.py` | 12-1 | Estrutura do teste de controle de RIP. |
| `exploit2.py` | 12-3 | Brute-force do stack canary. |
| `exploit3.py` | 12-4 | Leak da libc via ROP + `dup2`/`system`. |
| `exploit4.py` | 12-5 | PIE + canário. |

## Ambiente

- Linux x86-64, gcc e pwntools;
- o alvo escuta em `127.0.0.1:5555`;
- os exploits precisam de um servidor **rodando no seu host**, compilado
  exatamente com as flags de cada lab.

## Preparação

```bash
gcc vuln.c -o vuln -z noexecstack -no-pie -fstack-protector-strong
./vuln &
```

Para controle de RIP (Lab 12-1), compile também sem canário:

```bash
gcc vuln.c -o vuln -z noexecstack -no-pie
```

### Observação de auditoria

A estrutura `vuln.c` deste repositório é uma reconstrução do alvo descrito no
capítulo, usada para validar os exploits. Ela mostra o erro de projeto, mas
**não é um alvo de exploração confiável**: o canário do compilador atual pode
estar no frame de `main` e não no de `auth`, o que impede o brute-force de
funcionar como descrito. Para reproduzir os laboratórios do capítulo, use o
binário do alvo original (fornecido no material do curso) e confirme o offset
com `pattern search $rsp`.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| `Address already in use` | outro `./vuln` rodando | `pkill -f '^/tmp/vuln'; pkill -x vuln` | 
| `stack smashing detected` | canário ativo | compile sem canário ou use o Lab 12-3 |
| `Could not connect` | servidor não iniciou | rode `./vuln` e confira `ss -ltn | grep 5555` |