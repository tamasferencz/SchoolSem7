# ZH-kit

## Egyszer, előre
1. Docker Desktop: *Settings → General → Use Rosetta for x86_64/amd64 emulation on Apple Silicon* bekapcsolva.
2. VS Code: *File → Open Folder* → ez a `zh-kit` mappa.
3. `Cmd+Shift+P` → *Tasks: Run Task* → **ZH: Docker image elkeszitese (egyszer)** (pár perc, netet igényel).
4. Próba: nyisd meg `peldak/shift/tests/01.ok` → `Cmd+Shift+B` → írj be egy számot + Enter.

## A ZH-n
1. Docker Desktop indítása.
2. TMS-ből a kiinduló zip kicsomagolása a `work/` mappába.
3. Nyisd meg a feladat egyik tesztjét → `Cmd+Shift+B` (a változatlan kódon is fusson le).
4. Megoldás a `CHEATSHEET-1-lexer-parser-szemantika.md`, a `CHEATSHEET-2-kodgeneralas.md`, a `CHEATSHEET-3-kodgeneralas-modszer.md` és a `peldak/` alapján.
   Az üres `{ }` szabályokat kell kitölteni (keresés: `Cmd+Shift+F`).
5. Ellenőrzés: *Tasks: Run Task* → **ZH: osszes teszt ebben a feladatban**.
6. Beadás: **ZH: beadas (becsomagolas)** → a zip a `beadas/` mappában, a lista mutatja a tartalmát. Egyszer töltsd fel a TMS-be.

## Taskok (Cmd+Shift+P → Tasks: Run Task)
| Task | Mit csinál |
| --- | --- |
| ZH: futtasd ezt a tesztet (`Cmd+Shift+B`) | make + fordítás + nasm + gcc + futtatás a nyitott teszten |
| ZH: osszes teszt ebben a feladatban | a mappa összes tesztje: várt és kapott eredmény (OK / LEXICAL / SYNTAX / SEMANTIC ERROR), PASS / FAIL, összesítés |
| ZH: generalt assembly ennel a tesztnel | csak a generált `.asm` kiírása |
| ZH: shell a kontenerben | bash a konténerben (`/kit` = ez a mappa) |
| ZH: beadas (becsomagolas) | generált fájlok törlése + zip a `beadas/`-ba + tartalomlista |

Terminálból ugyanez: `./zh run peldak/shift/tests/01.ok`, `./zh test peldak/shift`, `./zh pack work/feladat`.

## Mappák
| Mappa | Tartalom |
| --- | --- |
| `MANUALIS.md` | **B terv**: kézi futtatás terminálból, ha a taskok vagy a szkriptek nem mennek |
| `MINTAK.md` | **kész akcióblokkok forma szerint**: 1/2/3 gyerekes, ugrásos, ciklusos kifejezések és utasítások |
| `MUVELETEK.md` | **kikereső**: melyik jelhez melyik assembly utasítás (`<=` → `setle al` stb.) |
| `GYORSTALPALO.md` | **innen kezdd**: végigvezetett első feladat + tanulási útvonal |
| `gyakorlo/` | 11 megoldatlan feladat könnyűtől nehézig, mindegyikben `FELADAT.md` |
| `zh1-megoldas/` | az 1. ZH (2026.05.13.) megoldása: a) valós, b) szöveg/karakter, c) intervallum – mindegyikben `MEGOLDAS.md` |
| `peldak/` | kidolgozott megoldások: shift, const, default_value, int-array, for, repeat, ternary, max, duplicate |
| `work/` | ide jön a ZH kiinduló kódja |
| `beadas/` | a becsomagolt zipek, időbélyeggel |
| `docker/`, `scripts/`, `zh` | a környezet, nem kell hozzányúlni |

## Tesztek elnevezése
A várt eredményt a tesztelő a fájlnévből olvassa ki: `*.ok` → le kell fordulnia;
`*lexical*` / `*lexikalis*` → LEXICAL ERROR; `*syntax*` / `*szintaktikus*` → SYNTAX ERROR; `*semantic*` → SEMANTIC ERROR.
Opcionálisan egy `.ok` teszt mellé: `<teszt>.input` (bemenet a read()-hez) és `<teszt>.expected` (várt kimenet, ezzel veti össze).
