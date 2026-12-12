#!/bin/bash
#
# run1.sh — ret2usr (kernel sem mitigação)
# run2.sh — stack canaries             (usa bzImage base + stackprotector-disabled)
# run3.sh — SMEP + KPTI                (bzImage base)
# run4.sh — SMEP + KPTI + SMAP         (bzImage base)
# run5.sh — SMEP + KPTI + SMAP + KASLR (bzImage base, com -append nokaslr)
#
# Requisitos:
#   * kernel e initramfs gerados por build.sh (../out)
#   * qemu-system-x86_64 e hardware KVM (ou remova -enable-kvm/-cpu host)
#
# A pasta ../shared é compartilhada com o guest em /home/shared via 9p e
# contém os exploits (exploit1, leak, exploit3 ...) e o módulo greysouls.ko.
#
# Uso: ./run1.sh   (e mantenha o terminal aberto; o gdb conecta em :1234)

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
OUT="$HERE/../out"
SHARED="$HERE/../shared"
LAB="$ROOT"

CACHE="$LAB/.qemu-cache"
mkdir -p "$CACHE" "$SHARED"

sshkey() {
    if [ ! -f "$CACHE/key" ]; then
        ssh-keygen -q -t ed25519 -N '' -f "$CACHE/key"
    fi
    echo "$CACHE/key"
}

# Escolhe kernel e linha de comando conforme o cenário. Os mesmos scripts
# são copiados como run2.sh..run5.sh no repositório.
SCENARIO="${1:-$(basename "$0" .sh)}"
case "$SCENARIO" in
    run1) KERNEL="$OUT/stackprotector-disabled/bzImage"; APPEND="console=ttyS0 nokaslr kptr_restrict=0" ;;
    run2) KERNEL="$OUT/bzImage";                         APPEND="console=ttyS0 nokaslr kptr_restrict=0" ;;
    run3) KERNEL="$OUT/bzImage";                         APPEND="console=ttyS0 nokaslr kptr_restrict=0" ;;
    run4) KERNEL="$OUT/bzImage";                         APPEND="console=ttyS0 nokaslr kptr_restrict=0" ;;
    run5) KERNEL="$OUT/bzImage";                         APPEND="console=ttyS0 kptr_restrict=0" ;;
    *) echo "uso: ./run1.sh [run1|run2|run3|run4|run5]"; exit 1 ;;
esac

if [ ! -f "$KERNEL" ]; then
    echo "kernel não encontrado: $KERNEL (rode build.sh primeiro)"; exit 1
fi
INITRAMFS="$OUT/initramfs.cpio.gz"
if [ ! -f "$INITRAMFS" ]; then
    echo "initramfs não encontrado: $INITRAMFS (rode build.sh initramfs)"; exit 1
fi

# SMEP/SMAP/KASLR dependem da CPU. -cpu host exige KVM.
CPU=("host")
KVM=(-enable-kvm)
if ! [ -e /dev/kvm ]; then
    CPU=("max,+smep,+smap")
    KVM=()
fi

echo "[*] $SCENARIO: $KERNEL"
echo "[*] compartilhado: $SHARED -> /home/shared"
echo "[*] gdb: target remote :1234"

qemu-system-x86_64 \
    -m 1024 \
    "${KVM[@]}" \
    -cpu "${CPU[@]}" \
    -kernel "$KERNEL" \
    -initrd "$INITRAMFS" \
    -append "$APPEND panic=-1" \
    -nographic \
    -s \
    -fsdev local,id=fsdev0,path="$SHARED",security_model=none \
    -device virtio-9p-pci,fsdev=fsdev0,mount_tag=hostshare \
    -netdev user,id=net0 \
    -device virtio-net-pci,netdev=net0