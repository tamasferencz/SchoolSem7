# Kézi futtatás – ha a VS Code taskok vagy a `zh` szkript nem mennek

## 1. Belépés a konténerbe (Mac terminál)
```bash
cd "/Users/tamas/SchoolSem7/Compiler:Assambler/NewCourse/zh-kit"
docker run --rm -it --platform linux/amd64 --mount "type=bind,source=$(pwd),target=/kit" -w /kit fordprog-kit bash
```
A prompt `root@...:/kit#` lesz. A `zh-kit` mappa itt `/kit`.

Ha a `fordprog-kit` image hiányzik (`Unable to find image`): `docker build --platform linux/amd64 -t fordprog-kit docker` (a `zh-kit` mappában, net kell).

## 2. A konténerben: a feladat mappája
```bash
cd work/<feladat>          # vagy: cd gyakorlo/05-repeat, cd peldak/for
make                       # ha furcsa: make clean && make
```

## 3a. Csak lexer + parser (ZH-1 típus, nincs io.c)
```bash
./while tests/01.ok                    # a végén: start -> ... → OK
./while tests/01.syntax-error          # Line N: Syntax error.
./while tests/01.lexical-error         # Line N: Lexical error ...
```

## 3b. Kódgenerálás (van io.c)
```bash
./while tests/01.ok > out.asm          # ha hibát ír: szemantikus / szintaktikus / lexikális hiba
nasm -felf out.asm                     # → out.o
gcc -m32 -no-pie io.c out.o -o out     # → out
./out                                  # futtatás (read() esetén írj be számot + Enter)
./while tests/01.semantics-error       # Line N: ... Type error / Undeclared ... → jó
```
Egyben: `./while tests/01.ok > out.asm && nasm -felf out.asm && gcc -m32 -no-pie io.c out.o -o out && ./out`

A generált assembly megnézése: `cat out.asm`

## 4. Minden teszt egy sorban
```bash
for t in tests/*; do echo "== $t"; ./while "$t" > /dev/null && echo OK; done
```
A `.ok`-nál `OK`-nak kell állnia, a hibásaknál a megfelelő hibaüzenetnek.

## 5. Kilépés a konténerből
`exit` (a fájlok a Macen maradnak).

## 6. Beadás (Mac terminál, a konténeren KÍVÜL)
```bash
cd "/Users/tamas/SchoolSem7/Compiler:Assambler/NewCourse/zh-kit/work"
rm -f <feladat>/while <feladat>/lex.yy.cc <feladat>/parse.cc <feladat>/Parserbase.h <feladat>/out*
zip -r megoldas.zip <feladat>
unzip -l megoldas.zip                  # benne van-e a while.l, while.y, semantics.h – nem 0 bájt
```

## Ha a Docker egyáltalán nem indul
1. Docker Desktop újraindítása (menüsor bálna → *Quit*, majd újra elindítani), várj, amíg a bálna nem mozog.
2. Mac újraindítása.
3. Ha így sem: a lexer/parser része nélküle is megírható és beadható (a teszteket nem tudod futtatni, de a kód attól jó lehet) – szólj, és segítek ellenőrizni.
