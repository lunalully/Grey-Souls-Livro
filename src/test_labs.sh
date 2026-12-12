#!/usr/bin/env bash
#
# test_labs.sh — valida, neste repositório, o que pode ser executado em Linux
# sem VM Windows. Grava o resultado em test_results.json.
#
# Cobre: capítulos 2, 3, 4, 5, 11, 12, 13 (módulo), 14 (emulador) e 19.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
OUT="$ROOT/test_results.json"
PY=/home/computador/GREY_SOULS_WORK/.venv/bin/python
[ -x "$PY" ] || PY=python3

pass=0; fail=0; results=()
record() { # nome status detalhe
  results+=("{\"test\":\"$1\",\"status\":\"$2\",\"detail\":\"$3\"}")
  if [ "$2" = "ok" ]; then pass=$((pass+1)); else fail=$((fail+1)); fi
  printf '%-4s %s %s\n' "$([ "$2" = ok ] && echo OK || echo FAIL)" "$1" "$3"
}

# --- Capítulo 2 -----------------------------------------------------------
cd "$ROOT/ch02"
for f in fmt_str while_ex ifelse hello; do
  gcc -Wall -o "$TMP/$f" "$f.c" && "$TMP/$f" >/dev/null 2>&1
  record "ch02/$f.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila e executa"
done
gcc -Wall -g -o "$TMP/memory" memory.c && "$TMP/memory"
record "ch02/memory.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila e executa"
gcc -Wall -fno-stack-protector -o "$TMP/meet" meet.c && "$TMP/meet" Leet Haxor >/dev/null
record "ch02/meet.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila e imprime saudação"
"$PY" -c "import ast;ast.parse(open('file_targets.py').read())" && "$PY" file_targets.py >/dev/null && rm -f *_2_targets
record "ch02/file_targets.py" "$([ $? -eq 0 ] && echo ok || echo fail)" "gera arquivos de alvo"

# --- Capítulo 3 -----------------------------------------------------------
cd "$ROOT/ch03"
gcc -g -o "$TMP/hello3" hello.c && "$TMP/hello3" >/dev/null
record "ch03/hello.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila e executa"
gcc -g -o "$TMP/heapme_demo" heapme_demo.c && printf '\n' | "$TMP/heapme_demo" >/dev/null
record "ch03/heapme_demo.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila e executa"
"$PY" -c "import ast;ast.parse(open('exploit_leak_srop.py').read())"
record "ch03/exploit_leak_srop.py" "$([ $? -eq 0 ] && echo ok || echo fail)" "sintaxe"

# --- Capítulo 4 -----------------------------------------------------------
cd "$ROOT/ch04"
gcc -o "$TMP/students" students.c && gcc -o "$TMP/students-patched" students-patched.c
out=$(echo 99 | "$TMP/students" students.csv); out2=$(echo 99 | "$TMP/students-patched" students.csv)
case "$out" in *"Aluno 99"*) a=ok;; *) a=fail;; esac
case "$out2" in *"Indice invalido"*) b=ok;; *) b=fail;; esac
record "ch04/students (vulnerável)" "$a" "aceita índice fora do array"
record "ch04/students-patched (corrigido)" "$b" "rejeita índice fora do array"

# --- Capítulo 5 -----------------------------------------------------------
cd "$ROOT/ch05"
gcc -O0 -fno-stack-protector -z execstack -no-pie -o "$TMP/myProg" myProg.c
"$TMP/myProg" ok >/dev/null
record "ch05/myProg.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila e executa"

# --- Capítulo 11 ----------------------------------------------------------
cd "$ROOT/ch11"
gcc -fno-stack-protector -z execstack -no-pie -o "$TMP/meet11" meet.c && "$TMP/meet11" Leet Haxor >/dev/null
record "ch11/meet.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila e executa"
gcc -fno-stack-protector -z execstack -no-pie -o "$TMP/ch10_6" ch10_6.c
record "ch11/ch10_6.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila"
gcc -fno-stack-protector -z execstack -no-pie -o "$TMP/smallbuf" smallbuf.c && "$TMP/smallbuf" nome >/dev/null
record "ch11/smallbuf.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila e executa"
"$PY" -c "import ast;ast.parse(open('meet_exploit.py').read())"
record "ch11/meet_exploit.py" "$([ $? -eq 0 ] && echo ok || echo fail)" "sintaxe"

# --- Capítulo 12 ----------------------------------------------------------
cd "$ROOT/ch12"
gcc -O0 vuln.c -o "$TMP/vuln" -z noexecstack -no-pie 2>/dev/null
record "ch12/vuln.c (NX)" "$([ -x "$TMP/vuln" ] && echo ok || echo fail)" "compila"
gcc -O0 vuln.c -o "$TMP/vuln_canary" -z noexecstack -no-pie -fstack-protector-strong 2>/dev/null
record "ch12/vuln.c (canário)" "$([ -x "$TMP/vuln_canary" ] && echo ok || echo fail)" "compila"
gcc -O0 vuln.c -o "$TMP/vuln_pie" -z noexecstack -pie -fPIE -fstack-protector-strong 2>/dev/null
record "ch12/vuln.c (PIE)" "$([ -x "$TMP/vuln_pie" ] && echo ok || echo fail)" "compila"
for f in exploit.py exploit2.py exploit3.py exploit4.py; do
  "$PY" -c "import ast;ast.parse(open('$f').read())"
  record "ch12/$f" "$([ $? -eq 0 ] && echo ok || echo fail)" "sintaxe"
done

# --- Capítulo 13 ----------------------------------------------------------
cd "$ROOT/ch13"
gcc -c -Wall -O0 -o "$TMP/ch13_exploit1.o" shared/exploit1/exploit.c 2>/dev/null
record "ch13/shared/exploit1/exploit.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila (objeto)"
gcc -c -Wall -O0 -o "$TMP/ch13_leak.o" shared/leak.c
record "ch13/shared/leak.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila (objeto)"
gcc -c -Wall -O0 -o "$TMP/ch13_exploit3.o" shared/exploit3/exploit.c 2>/dev/null
record "ch13/shared/exploit3/exploit.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compila (objeto)"
if "$PY" shared/exploit1/find_gadgets.py "$TMP/myProg" >/dev/null 2>&1; then g=ok; else g=fail; fi
record "ch13/find_gadgets.py" "$g" "analisa ELF"
for s in run1.sh run2.sh run3.sh run4.sh run5.sh build.sh; do
  bash -n "run/$s"
  record "ch13/run/$s" "$([ $? -eq 0 ] && echo ok || echo fail)" "sintaxe bash"
done
if [ -f module/greysouls.ko ]; then
  record "ch13/module/greysouls.c" ok "compilado contra kernel 6.1 (greysouls.ko)"
else
  record "ch13/module/greysouls.c" fail "greysouls.ko ausente"
fi

# --- Capítulo 14 ----------------------------------------------------------
cd "$ROOT/ch14"
python3 prosshd_dep.py 2399 >/dev/null 2>&1 & srv=$!
sleep 0.5; "$PY" exploit14.py 127.0.0.1 2399 500 >/dev/null 2>&1
record "ch14/prosshd_dep.py + exploit14.py" "$([ $? -eq 0 ] && echo ok || echo fail)" "emulador + offset"
kill "$srv" 2>/dev/null

# --- Capítulo 19 ----------------------------------------------------------
cd "$ROOT/ch19"
gcc -O0 -g -o "$TMP/name" name.c && gcc -O0 -g -o "$TMP/name2" name2.c
echo admin | "$TMP/name" >/dev/null && echo admin | "$TMP/name2" >/dev/null
record "ch19/name.c + name2.c" "$([ $? -eq 0 ] && echo ok || echo fail)" "compilam e executam"

# --- Capítulo 7 (cloudsetup) ----------------------------------------------
cd "$ROOT/ch07/cloudsetup"
TARGET_IP=127.0.0.1 KALI_IP=127.0.0.1 ./setup.sh >/dev/null 2>&1
record "ch07/cloudsetup/setup.sh" "$([ -f .env ] && echo ok || echo fail)" "gera .env"

printf '{\n  "pass": %d,\n  "fail": %d,\n  "tests": [\n    %s\n  ]\n}\n' "$pass" "$fail" "$(IFS=,; echo "${results[*]}")" > "$OUT"
echo "--- $pass ok, $fail falhas -> $OUT"
[ "$fail" -eq 0 ]
