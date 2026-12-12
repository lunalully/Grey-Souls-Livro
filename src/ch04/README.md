# Capítulo 4 — Introdução ao Ghidra

Programa-alvo do capítulo: um gerenciador de notas de alunos que lê um CSV e
tem uma falha de índice fora de limite em `ViewStudentGrades()`.

| Arquivo | Papel |
| --- | --- |
| `students.c` | Versão vulnerável (compila o binário `students`) |
| `students-patched.c` | Versão corrigida (compila `students-patched`; é a base do Laboratório 4-2) |
| `students.csv` | Dados usados pelo programa: `id,nome,nota` |

## Compilação

```bash
gcc -o students students.c
gcc -o students-patched students-patched.c
```

Mantenha `-O0` (padrão) e não use `-s`: os nomes `LoadStudents`,
`ViewStudentGrades` e `students` são o ponto de partida das anotações do
Laboratório 4-1.

## Uso

```bash
./students students.csv
Indice do aluno: 2
```

- `students` aceita um índice fora do número de alunos (99) e lê dados fora
  do array — é a falha analisada no capítulo.
- `students-patched` valida o índice e recusa valores fora do intervalo.

Para o Laboratório 4-2, compile as duas versões, carregue no Ghidra e faça o
diff; a diferença está na validação em `ViewStudentGrades`.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| `fopen: No such file or directory` | CSV não encontrado | rode no diretório do arquivo ou passe o caminho |
| Ghidra não decompila | falta JDK compatível | instale o JDK indicado na documentação do Ghidra |