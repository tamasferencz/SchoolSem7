#!/bin/bash
# A kontenerben fut. Hasznalat: test-all.sh <mappa vagy fajl a feladaton belul>
# Vart eredmeny a fajlnevbol: *.ok, *lexical*, *syntax*, *semantic* (es magyar nevek).
# Opcionalis: <teszt>.input (bemenet) es <teszt>.expected (vart kimenet) a .ok tesztekhez.
source /kit/scripts/projdir.sh
source /kit/scripts/classify.sh
proj="$(find_proj "$1")"
cd "$proj" || exit 1
echo "${B}### $(basename "$proj")${N}"
rm -f parse.cc   # bisonc++ mindig fusson ujra, hogy a conflict figyelmeztetes latszodjon
if ! make >/tmp/make.log 2>&1; then cat /tmp/make.log; echo "${R}FAIL: make hiba, a fordito nem fordul le${N}"; exit 1; fi
grep -i "conflict" /tmp/make.log && echo "${Y}FIGYELEM: a bisonc++ conflictot jelez (lasd fent) - precedencia vagy dupla szabaly${N}"
parseonly=0; [ -f io.c ] || parseonly=1   # lexer/parser ZH: nincs kodgeneralas
[ $parseonly -eq 1 ] && echo "(csak lexikalis + szintaktikus elemzes: .ok = hiba nelkul vegigmegy)"

pass=0; total=0
for t in tests/*; do
    [ -f "$t" ] || continue
    case "$t" in *.input|*.expected) continue ;; esac
    total=$((total+1))
    name="$(basename "$t")"
    exp="$(expected_of "$t")"
    ./while "$t" > /tmp/out.asm 2> /tmp/err.txt
    rc=$?
    got="$(got_of $rc /tmp/err.txt)"
    msg="$(head -c 200 /tmp/err.txt | tr '\n' ' ')"
    detail=""
    ok=0
    if [ "$exp" = "OK" ] && [ $parseonly -eq 1 ]; then
        if [ "$got" = "OK" ]; then ok=1; detail="$(tail -n 1 /tmp/out.asm)"; else detail="$msg"; fi
    elif [ "$exp" = "OK" ]; then
        if [ "$got" = "OK" ]; then
            if nasm -felf /tmp/out.asm -o /tmp/out.o 2>/tmp/err.txt && gcc -m32 -no-pie -z noexecstack io.c /tmp/out.o -o /tmp/out 2>>/tmp/err.txt; then
                inp=/dev/null; [ -f "$t.input" ] && inp="$t.input"
                timeout 5 /tmp/out < "$inp" > /tmp/run.txt 2>&1; rrc=$?
                outline="$(tr '\n' ' ' < /tmp/run.txt)"
                if [ $rrc -ge 124 ]; then got="RUNTIME CRASH"; [ $rrc -eq 124 ] && got="TIMEOUT (vegtelen ciklus?)"; detail="kimenet: $outline"
                elif [ -f "$t.expected" ]; then
                    if diff -q -w /tmp/run.txt "$t.expected" >/dev/null; then ok=1; detail="kimenet: $outline (= vart)"
                    else got="ROSSZ KIMENET"; detail="kapott: $outline | vart: $(tr '\n' ' ' < "$t.expected")"; fi
                else ok=1; detail="kimenet: $outline (nincs .expected, nezd meg kezzel)"; fi
            else got="NASM/GCC HIBA"; detail="$(head -c 200 /tmp/err.txt | tr '\n' ' ')"; fi
        else detail="$msg"; fi
    else
        detail="$msg"
        if [ "$exp" = "ANY ERROR" ]; then [ "$got" != "OK" ] && [ "$got" != "CRASH" ] && ok=1
        else [ "$got" = "$exp" ] && ok=1; fi
    fi
    if [ $ok -eq 1 ]; then pass=$((pass+1)); printf '%sPASS%s  %-28s vart: %-15s kapott: %-15s %s\n' "$G" "$N" "$name" "$exp" "$got" "$detail"
    else printf '%sFAIL%s  %-28s vart: %-15s kapott: %-15s %s\n' "$R" "$N" "$name" "$exp" "$got" "$detail"; fi
done
if [ $pass -eq $total ]; then echo "${G}OSSZESEN: $pass/$total PASS${N}"; else echo "${R}OSSZESEN: $pass/$total PASS${N}"; fi
echo
