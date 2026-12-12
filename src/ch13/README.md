# Capítulo 13 — Exploits de kernel Linux

## Estrutura

| Caminho | Descrição |
| --- | --- |
| `module/greysouls.c` | Módulo vulnerável por projeto (`/proc/greysouls`) |
| `module/Makefile` | Compilação externa à árvore (`make KDIR=...`) |
| `run/run1.sh` … `run5.sh` | Scripts QEMU para cada cenário de mitigação |
| `run/build.sh` | Baixa/compila o kernel 5.14.17, as variantes, o módulo e o initramfs |
| `shared/exploit1/exploit.c` | ret2usr (sem SMEP/SMAP) |
| `shared/leak.c` | Leak do canário pela leitura do `/proc` |
| `shared/exploit3/exploit.c` | ROP de kernel (SMEP + KPTI) |
| `shared/exploit1/find_gadgets.py` | Substitui o Ropper para os gadgets do lab |

## Ambiente

- QEMU (`qemu-system-x86_64`) com KVM, ou sem KVM usando
  `-cpu max,+smep,+smap`;
- kernel Linux 5.14.17 compilado por `run/build.sh`;
- busybox estático no initramfs (`/bin/busybox`).

## Passo a passo

```bash
sudo apt install build-essential libncurses-dev bison flex libssl-dev \
                 libelf-dev bc qemu-system-x86 qemu-utils cpio busybox-static
cd run
./build.sh              # kernel + variante sem canário + módulo + initramfs
sudo cp /usr/bin/busybox ../initramfs/bin/busybox && ./build.sh initramfs
./run1.sh               # terminal 1 (QEMU + gdb server em :1234)
gdb ../out/vmlinux -ex 'target remote :1234'
```

Dentro do guest:

```sh
cat /proc/kallsyms | grep -E 'prepare_kernel_cred|commit_creds'
/home/shared/exploit1
```

## Cenários

| Script | Mitigações | Kernel |
| --- | --- | --- |
| `run1.sh` | nenhuma (sem canário) | `stackprotector-disabled/bzImage` |
| `run2.sh` | stack canary | `bzImage` |
| `run3.sh` | canary + SMEP + KPTI | `bzImage` |
| `run4.sh` | + SMAP | `bzImage` |
| `run5.sh` | + KASLR | `bzImage` (sem `nokaslr`) |

SMEP/SMAP dependem do modelo de CPU do QEMU; confirme com
`grep -o -w 'smep\|smap' /proc/cpuinfo`.

## Observações de auditoria

- O módulo foi compilado e verificado contra o kernel 6.1 (`make` sem erros).
  A execução no 5.14.17 segue o procedimento do `run/build.sh`.
- Os endereços de gadgets e símbolos do capítulo são do vmlinux do
  laboratório; recapture-os no seu build com `shared/exploit1/find_gadgets.py`
  ou Ropper.
- O offset 24 do canário vale para a compilação do laboratório; recapture com
  `cyclic` no seu kernel.

## Problemas comuns

| Sintoma | Causa | Solução |
| --- | --- | --- |
| kernel panic imediato | mitigação ativa | rode o `runN.sh` correspondente | 
| `/proc/greysouls` não existe | módulo não carregado | `insmod greysouls.ko` no guest | 
| SMEP não aparece | CPU sem suporte | use `-cpu host` com KVM |