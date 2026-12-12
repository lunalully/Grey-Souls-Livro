#!/bin/bash
#
# build.sh — compila o kernel 5.14.17 do laboratório e as variantes de
# mitigação usadas no Capítulo 13.
#
# Pré-requisitos (Kali/Debian):
#   sudo apt install build-essential libncurses-dev bison flex libssl-dev \
#                    libelf-dev bc qemu-system-x86 qemu-utils cpio
# Uso:
#   ./build.sh            # baixa e compila tudo (demora bastante)
#   ./build.sh kernel     # apenas o kernel base (stackprotector ligado)
#   ./build.sh nossp      # variante sem stack canaries
#   ./build.sh module     # apenas o módulo greysouls
#   ./build.sh initramfs  # apenas o initramfs
#
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/kernel/linux-5.14.17"
OUT="$HERE/out"
KVER=5.14.17
BASE=https://cdn.kernel.org/pub/linux/kernel/v5.x/linux-$KVER.tar.xz

mkdir -p "$OUT" "$HERE/kernel"

fetch() {
    if [ ! -d "$SRC" ]; then
        if [ ! -f "$HERE/kernel/linux-$KVER.tar.xz" ]; then
            echo "[*] baixando linux-$KVER"
            curl -L "$BASE" -o "$HERE/kernel/linux-$KVER.tar.xz"
        fi
        tar -xf "$HERE/kernel/linux-$KVER.tar.xz" -C "$HERE/kernel"
    fi
}

# Copia o .config e força as opções relevantes para o lab.
prepare_config() {
    local dest="$SRC/.config"
    if [ ! -f "$HERE/kernel/config.base" ]; then
        # Base mínima para boot em QEMU com virtio, 9p e procfs.
        make -C "$SRC" defconfig
        cat >> "$SRC/.config" <<'CFG'
CONFIG_NET_9P=y
CONFIG_NET_9P_VIRTIO=y
CONFIG_9P_FS=y
CONFIG_VIRTIO_PCI=y
CONFIG_VIRTIO_BLK=y
CONFIG_VIRTIO_NET=y
CONFIG_PROC_FS=y
CONFIG_DEVMEM=y
CONFIG_KALLSYMS=y
CONFIG_KALLSYMS_ALL=y
CONFIG_GDB_SCRIPTS=y
CONFIG_DEBUG_INFO=y
CONFIG_FRAME_POINTER=y
CONFIG_SELINUX=n
CONFIG_MODULES=y
CONFIG_MODULE_UNLOAD=y
CFG
        make -C "$SRC" olddefconfig
        cp "$SRC/.config" "$HERE/kernel/config.base"
    else
        cp "$HERE/kernel/config.base" "$dest"
    fi
}

build_kernel() {
    fetch
    prepare_config
    # run3.sh/run4.sh/run5.sh esperam SMEP, KPTI e SMAP no kernel.
    scripts/config --file "$SRC/.config" \
        --enable X86_SMAP --enable PAGE_TABLE_ISOLATION \
        --enable X86_UMIP --enable STRICT_KERNEL_RWX --enable STRICT_MODULE_RWX \
        --enable RANDOMIZE_BASE --enable STACKPROTECTOR --enable STACKPROTECTOR_STRONG \
        --enable CC_OPTIMIZE_FOR_PERFORMANCE
    make -C "$SRC" olddefconfig
    make -C "$SRC" -j"$(nproc)" bzImage modules
    cp "$SRC/arch/x86/boot/bzImage" "$OUT/bzImage"
    # vmlinux com símbolos para o gdb/ropper
    cp "$SRC/vmlinux" "$OUT/vmlinux"
    echo "[*] kernel base gerado"
}

build_nossp() {
    fetch
    [ -f "$OUT/bzImage" ] || build_kernel
    cp "$HERE/kernel/config.base" "$SRC/.config"
    scripts/config --file "$SRC/.config" \
        --enable X86_SMAP --enable PAGE_TABLE_ISOLATION \
        --enable RANDOMIZE_BASE --disable STACKPROTECTOR --disable STACKPROTECTOR_STRONG
    make -C "$SRC" olddefconfig
    make -C "$SRC" -j"$(nproc)" bzImage
    mkdir -p "$OUT/stackprotector-disabled"
    cp "$SRC/arch/x86/boot/bzImage" "$OUT/stackprotector-disabled/bzImage"
    echo "[*] variante sem stack protector gerada"
}

build_module() {
    make -C "$HERE/module" KDIR="$SRC"
    cp "$HERE/module/greysouls.ko" "$OUT/greysouls.ko"
}

build_initramfs() {
    local root="$HERE/initramfs"
    mkdir -p "$root"/{bin,sbin,etc,proc,sys,dev,home/shared}
    if [ ! -x "$root/bin/busybox" ]; then
        echo "[!] coloque um busybox estático em $root/bin/busybox"
        echo "    (pacote busybox-static; cp /bin/busybox $root/bin/busybox)"
        exit 1
    fi
    for applet in sh mount ls cat echo dmesg insmod id; do
        ln -sf busybox "$root/bin/$applet"
    done
    cat > "$root/init" <<'INIT'
#!/bin/sh
mount -t proc none /proc
mount -t sysfs none /sys
mount -t 9p -o trans=virtio,version=9p2000.L hostshare /home/shared
insmod /home/shared/greysouls.ko || true
echo "guest ready: /proc/greysouls"
exec setsid /bin/sh
INIT
    chmod +x "$root/init"
    ( cd "$root" && find . | cpio -o -H newc ) | gzip > "$OUT/initramfs.cpio.gz"
    echo "[*] initramfs gerado"
}

case "${1:-all}" in
    kernel) build_kernel ;;
    nossp) build_nossp ;;
    module) build_module ;;
    initramfs) build_initramfs ;;
    all) build_kernel; build_nossp; build_module; build_initramfs ;;
    *) echo "uso: $0 [kernel|nossp|module|initramfs|all]"; exit 1 ;;
esac