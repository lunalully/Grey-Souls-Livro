# Capítulo 18 — Pós-exploração em ambientes Windows modernos

## Arquivos

O capítulo usa um domínio Active Directory próprio (`GREY`) montado no
Capítulo 17/ambiente de nuvem. Este diretório contém o inventário gerado pelo
`cloudsetup` e notas de configuração.

## Ambiente

- controlador de domínio `GREY` com usuário `target` (grupo padrão);
- estação Windows 10 ingressada no domínio;
- Kali com `powershell-empire`, `crackmapexec`/`netexec` opcionais.

## Uso

```bash
cat ../ch07/cloudsetup/inventory.txt
```

O inventário traz os IPs de ataque (Kali) e do alvo, e é a fonte usada pelos
comandos do capítulo.

## Técnicas do capítulo

| Lab | Técnica |
| --- | --- |
| 18-1 | `whoami /user /groups /priv` |
| 18-2 | coleta com Seatbelt |
| 18-3 | recon de domínio (PowerView/BloodHound) |
| 18-4 | escalada local (unquoted service path) |
| 18-5 | escalada em AD (Kerberoasting) |
| 18-6 | persistência (DCSync/golden ticket em lab) |

## Observações de auditoria

- O comando `whoami` contempla todos os casos descritos no capítulo; os
  resultados dependem do token da sessão.
- Senhas e hashes do laboratório são sintéticos; troque-os antes de expor
  qualquer VM na rede.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| Seatbelt não executa | AMSI/Defender | desative em VM ou compile a versão assinada | 
| Kerberoasting sem resultado | contas sem SPN | crie as contas de serviço do capítulo |