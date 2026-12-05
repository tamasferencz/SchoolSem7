#!/bin/bash
# A kontenerben fut. Hasznalat: run.sh <tesztfajl> [asm]
source /kit/scripts/projdir.sh
source /kit/scripts/classify.sh
t="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
[ -f "$t" ] || { echo "Nincs ilyen tesztfajl: $1 (nyiss meg egy tesztet a tests/ mappabol)"; exit 1; }
proj="$(find_proj "$t")"
cd "$proj" || exit 1
exp="$(expected_of "$t")"

rm -f parse.cc
if ! make >/tmp/make.log 2>&1; then cat /tmp/make.log; echo "${R}MAKE HIBA - a fordito nem fordul le (lasd fent)${N}"; exit 1; fi
grep -i "conflict" /tmp/make.log && echo "${Y}FIGYELEM: a bisonc++ conflictot jelez - precedencia vagy dupla szabaly${N}"

./while "$t" > /tmp/out.asm 2> /tmp/err.txt
rc=$?
got="$(got_of $rc /tmp/err.txt)"
cat /tmp/err.txt
if [ "$got" != "OK" ]; then
    if [ "$got" = "$exp" ] || { [ "$exp" = "ANY ERROR" ] && [ "$got" != "CRASH" ]; }; then
        echo "${G}${got}  (vart: $exp) -> PASS${N}"
    else
        echo "${R}${got}  (vart: $exp) -> FAIL${N}"
    fi
    exit 0
fi
if [ ! -f io.c ]; then   # lexer/parser ZH: nincs assembly, a kimenet a levezetes
    cat /tmp/out.asm
    if [ "$exp" = "OK" ]; then echo "${G}OK - vegigment hiba nelkul -> PASS${N}"; else echo "${R}OK - vegigment, pedig $exp kellett volna -> FAIL${N}"; fi
    exit 0
fi
if [ "$2" = "asm" ]; then cat /tmp/out.asm; exit 0; fi
nasm -felf /tmp/out.asm -o /tmp/out.o || { echo "${R}NASM HIBA - nezd meg a generalt assemblyt (ZH: generalt assembly task)${N}"; exit 1; }
gcc -m32 -no-pie -z noexecstack io.c /tmp/out.o -o /tmp/out || { echo "${R}GCC HIBA${N}"; exit 1; }
if [ "$exp" != "OK" ]; then echo "${R}OK - lefordult, pedig $exp kellett volna -> FAIL${N}"; exit 0; fi
echo "${Y}== futtatas (ha read() van benne: irj be szamot + Enter)${N}"
/tmp/out; rrc=$?
if [ $rrc -ge 128 ]; then echo "${R}RUNTIME CRASH (exit $rrc)${N}"; else echo "${G}OK - lefordult es lefutott${N}"; fi
[ -f "$t.expected" ] && echo "vart kimenet: $(tr '\n' ' ' < "$t.expected")"
