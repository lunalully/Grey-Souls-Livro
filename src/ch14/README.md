# Capítulo 14 — Exploração básica em Windows

## Arquivos

| Arquivo | Lab | Descrição |
| --- | --- | --- |
| `prosshd_dep.py` | 14-3 | Emulador local do ProSSHD (caminho copiado em buffer de 500 bytes) |
| `exploit14.py` | 14-3 | Envia um caminho cíclico e calcula o offset |

O ProSSHD original (exploit-db 11618) não é redistribuído: o capítulo usa
o programa histórico em uma VM Windows 10 x64 20H2, e a instalação é feita
pelo instalador oficial citado no texto.

## Uso do emulador

```bash
python3 prosshd_dep.py 2222 &
python3 exploit14.py 127.0.0.1 2222 500
```

O emulador serve para praticar o **formato** do exploit (geração do padrão,
envio e cálculo do offset) em Linux, antes de reproduzir o lab no Windows.

## No Windows

1. VM com VMware/VirtualBox em rede **host-only**;
2. Immunity Debugger com o plugin Mona em `PyCommands\mona.py`;
3. `!mona config -set workingfolder C:\grey-souls-lab\mona_logs\%p`;
4. `!mona pc 500` gera o padrão usado pelo `exploit14.py`.

## Observações de auditoria

- O DEP deve estar desativado para o ProSSHD durante os labs de shellcode;
  os labs de ROP (14-6) já trabalham com DEP ativo.
- O link de download do ProSSHD no exploit-db pode exigir cadastro; mantenha
  a versão documentada e não atualize a VM sem snapshot.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| ProSSHD fecha após o trial | relógio do sistema | use snapshot datado, sem sincronizar hora | 
| Immunity não anexa | DEP/porta | desative DEP para o executável e desligue o firewall |