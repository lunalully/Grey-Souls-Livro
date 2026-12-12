# Capítulo 19 — Exploração de patches da nova geração

## Arquivos

| Arquivo | Descrição |
| --- | --- |
| `name.c` | Binário de referência (Lab 1 do repositório) |
| `name2.c` | Versão "patchada" (Lab 1) |

## Compilação

```bash
gcc -O0 -g -o name  name.c
gcc -O0 -g -o name2 name2.c
```

Copie os dois binários para `C:\grey-souls-lab\app_diff\` na VM Windows e
faça o diff no IDA/BinDiff.

## Ferramentas

- BinDiff/BinExport (Google, <https://github.com/google/binexport>);
- BinDiffHelper (<https://github.com/ubfx/BinDiffHelper>);
- turbodiff (CoreLabs, histórico — pode exigir ambiente antigo).

## Observações

- O par `name`/`name2` troca `strncmp` por `memcmp`; o diff mostra a mudança
  na função `main`.
- Patches da Microsoft são cumulativos: compare sempre com o patch
  imediatamente anterior no mesmo branch.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| BinDiff não abre os binários | export BinExport ausente | compile o BinExport2 no Ghidra | 
| Diff sem similaridade | binários compilados com flags diferentes | use `-O0 -g` nos dois |