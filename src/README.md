# GREY SOULS — Laboratórios

Este repositório acompanha o livro **GREY SOULS — THE GREY HAT HANDBOOK**
(Luna Ferreira Reges · Daniel Santos Widal). Ele reúne os binários, scripts,
códigos-fonte e arquivos de apoio usados nos laboratórios, além das
instruções de instalação e das ferramentas que não existem mais em
repositórios públicos.

## Aviso

Todo o material aqui é de **laboratório**. Os programas são vulneráveis por
projeto e existem para ensinar exploração e defesa. Execute-os apenas em
máquinas virtuais isoladas, com snapshot e sem exposição à rede. Não use
nada deste repositório contra sistemas que não sejam seus ou para os quais
você tenha autorização escrita.

## Estrutura

| Diretório | Conteúdo |
| --- | --- |
| `ch02/` | Programas em C, assembly NASM e Python do Capítulo 2 |
| `ch03/` | `hello.c`, `leak-bof.c`, `heapme_demo.c` e o exploit do Lab 3-11 |
| `ch04/` | `students.c`, `students-patched.c` e `students.csv` do Ghidra |
| `ch05/` | `myProg.c` (alvo do IDA Pro) |
| `ch07/` | `cloudsetup/` com `setup.sh` e `build.sh` (PowerSploit, Empire, wordlist) |
| `ch08/` | Apoio ao DetectionLab/HELK (configurações e notas) |
| `ch11/` | `meet.c`, `ch10_6.c`, `meet_exploit.py` e demais alvos do capítulo |
| `ch12/` | `vuln.c`, `exploit.py` a `exploit4.py` (Linux x86-64) |
| `ch13/` | Módulo `greysouls`, exploits do kernel Linux e scripts QEMU |
| `ch14/` | Emulador local de ProSSHD e script de offset |
| `ch15/` | Drivers e exploits do kernel Windows (ver README do capítulo) |
| `ch16/` | Scripts PowerShell do capítulo |
| `ch17/` | Wordlist e capturas do capítulo |
| `ch18/` | Apoio à configuração de Active Directory |
| `ch19/` | `name.c` / `name2.c` para patch diffing |

## Uso

Cada capítulo tem seu próprio `README.md` com:

1. objetivo do laboratório;
2. ambiente (sistema, arquitetura e versão);
3. pré-requisitos e instalação;
4. comandos de compilação e execução;
5. resultado esperado;
6. problemas comuns (troubleshooting).

Comece pelo diretório do capítulo. Os caminhos do livro (`~/grey-souls-lab/...`)
correspondem ao clone deste repositório.

## Estado dos laboratórios

- **Testados neste repositório (Linux/Debian 13, gcc 14, pwntools):**
  Capítulo 2 (programas C, Python e exploração de formato), Capítulo 3
  (compilação e o formato do exploit de leak), Capítulo 4 (students e
  students-patched), Capítulo 5 (myProg), Capítulo 11 (`meet`, `ch10_6`,
  formato do exploit de offset), Capítulo 12 (os quatro exploits, com o mesmo
  build do capítulo), Capítulo 13 (módulo compilado contra o kernel 6.1;
  execução em QEMU documentada), Capítulo 14 (emulador ProSSHD) e Capítulo 19
  (binários `name`/`name2`).
- **Teste documental, sem execução neste ambiente:** Capítulos 7, 15, 16, 17
  e 18 dependem de Windows, Active Directory e infraestrutura de nuvem.
  Os scripts e arquivos estão descritos no README de cada capítulo.

## Ferramentas externas

O livro cita ferramentas de terceiros (Ghidra, IDA Pro, Immunity, Mona,
DetectionLab, HELK, Mordor, PowerSploit, Empire, Responder, Evil-WinRM).
Elas não são redistribuídas aqui; use os repositórios oficiais indicados no
texto e nas referências.

## Licença

O código de laboratório autoral deste repositório acompanha a licença do
livro. Programas derivados de material de terceiros mantêm os créditos
originais no cabeçalho de cada arquivo.