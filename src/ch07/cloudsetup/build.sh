#!/usr/bin/env bash
#
# build.sh — monta o pacote de laboratório dos capítulos 7, 16, 17 e 18.
#
# Gera em ./dist:
#   powersploit/            PowerSploit clonado localmente
#   Empire/                 PowerShell Empire (BC Security)
#   lab16-wordlist.txt      wordlist sintética do Lab 17-1 (estações + "password")
#   rockyou-mini.txt        recorte do rockyou (10 mil senhas) para o Lab 18
#   inventory.txt           inventário de hosts do laboratório
#
# A wordlist do capítulo não é redistribuída: o livro descreve uma lista curta
# com a raiz do nome da estação + "password". Este script reconstrói uma lista
# equivalente e, para o capítulo 18, baixa um recorte público do rockyou do
# SecLists (danielmiessler/SecLists).
#
# Uso:
#   ./setup.sh && ./build.sh
#
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
DIST="$HERE/dist"
mkdir -p "$DIST"

[ -f "$HERE/.env" ] && set -a && . "$HERE/.env" && set +a

echo "[*] PowerSploit"
if [ ! -d "$DIST/powersploit/.git" ]; then
    git clone --depth 1 https://github.com/PowerShellMafia/PowerSploit.git "$DIST/powersploit"
fi

echo "[*] PowerShell Empire"
if [ ! -d "$DIST/Empire/.git" ]; then
    git clone --depth 1 https://github.com/BC-SECURITY/Empire.git "$DIST/Empire"
fi

echo "[*] wordlist do Lab 17-1 (estações + palavra 'password')"
python3 - "$DIST/lab16-wordlist.txt" <<'PY'
import sys
stations = ["ws01", "ws02", "ws03", "ws04", "ws05", "pc01", "pc02", "srv01"]
seeds = set()
for s in stations:
    seeds.add(s + "password")
    seeds.add(s + "Password")
    seeds.add(s + "Password!")
    seeds.add(s + "password1")
seeds |= {"Winter2021!", "Password1", "Welcome1", "Lab2021!", "GREY2021!"}
with open(sys.argv[1], "w", encoding="utf-8") as fh:
    for s in sorted(seeds):
        fh.write(s + "\n")
print(f"  {len(seeds)} senhas")
PY

echo "[*] recorte do rockyou (10 mil senhas, para o Lab 18)"
if [ ! -s "$DIST/rockyou-mini.txt" ]; then
    TMP=$(mktemp -d)
    URL="https://raw.githubusercontent.com/danielmiessler/SecLists/master/Passwords/Leaked-Databases/rockyou.txt.tar.gz"
    ALT="https://raw.githubusercontent.com/danielmiessler/SecLists/master/Passwords/Leaked-Databases/rockyou-75.txt"
    if curl -fsSL --max-time 120 "$URL" -o "$TMP/rockyou.txt.tar.gz"; then
        tar -xzf "$TMP/rockyou.txt.tar.gz" -C "$TMP"
        head -n 10000 "$TMP/rockyou.txt" > "$DIST/rockyou-mini.txt"
    elif curl -fsSL --max-time 90 "$ALT" -o "$TMP/top.txt"; then
        head -n 10000 "$TMP/top.txt" > "$DIST/rockyou-mini.txt"
    else
        echo "não foi possível baixar a wordlist; use uma lista local" >&2
        echo "rockyou indisponível" > "$DIST/rockyou-mini.txt"
    fi
    rm -rf "$TMP"
fi

echo "[*] inventário"
: "${TARGET_IP:=127.0.0.1}" ; : "${KALI_IP:=127.0.0.1}"
{
    echo "# host name role"
    echo "$KALI_IP kali attacker"
    echo "$TARGET_IP target victim"
    [ -n "${UTIL_IP:-}" ] && echo "$UTIL_IP util tooling"
    [ -n "${LOGGER_IP:-}" ] && echo "$LOGGER_IP logger analytics"
} > "$HERE/inventory.txt"

echo "[*] pronto: $DIST"
ls -la "$DIST"
wc -l "$DIST/lab16-wordlist.txt" "$DIST/rockyou-mini.txt" 2>/dev/null | head -3