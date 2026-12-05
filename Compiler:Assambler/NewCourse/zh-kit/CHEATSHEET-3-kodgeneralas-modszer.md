# Cheatsheet 3 – Kódgenerálás 3 lépésben

**1. Leírod magyarul** lépésenként, mit csináljon a program  →  **2. Lefordítod soronként** a táblázattal  →  **3. Becsomagolod** C++ szövegbe.

---

## 1. lépés: magyarul (pszeudokód)
Írd le lépésenként, mit csináljon a gép. Csak az alábbi táblázat bal oszlopának mondatait használd – így a 2. lépés gépies.

## 2. lépés: fordítótábla (magyar mondat → assembly)

| Magyarul | Assembly (egy sor = egy `"...\n"`) |
| --- | --- |
| **számold ki az N. gyereket** (eredmény eax / al) | `$N->expr_code` |
| tedd félre az eax-et | `push eax` |
| vedd vissza ebx-be / ecx-be | `pop ebx` / `pop ecx` |
| eax := szám | `mov eax, 5` |
| eax := változó | `mov eax, [L]` (boolean: `mov al, [L]`) |
| változó := eax | `mov [L], eax` (boolean: `mov [L], al`) |
| változó := változó + 1 | `inc dword [L]` |
| ecx := eax | `mov ecx, eax` |
| eax := eax + ebx / − / * | `add eax, ebx` / `sub eax, ebx` / `mul ebx` |
| eax := eax / ebx, maradék edx | `xor edx, edx` (osztás előtt) + `div ebx` |
| al := (eax < ebx) | `cmp eax, ebx` + `setl al` (`setg` `sete` `setle` `setge` `setne`) |
| **itt egy címke** | `L1:` |
| ugorj L1-re | `jmp L1` |
| ha al igaz, ugorj / ha hamis, ugorj | `cmp al, 1` + `je near L1` / `jne near L1` |
| ha eax > ebx ugorj (≥ < ≤ = ≠) | `cmp eax, ebx` + `jg` (`jge` `jl` `jle` `je` `jne`) `near L1` |
| ha ecx == 0 ugorj | `cmp ecx, 0` + `je near L1` |
| ecx := ecx − 1 | `dec ecx` |
| futtasd az utasítás(oka)t | `*$N` |
| írd ki eax-et | `push eax` + `call write_unsigned` + `add esp,4` |
| olvass be eax-be | `call read_unsigned` |
| a tömb i. eleme (ecx = i) | `[L+4*ecx]` |

**Ökölszabályok:**
- Két gyerek esetén **előbb a jobb** (`$3`) → `push`, aztán a bal (`$1`) → `pop ebx`. Így a bal az `eax`-ben, a jobb az `ebx`-ben van.
- Egy `call` vagy egy gyerek kódja **elrontja** az `eax`-et (és a `call` az `ecx`, `edx`-et is) → előtte `push`, utána `pop`.
- Minden ugrási célnak **saját, új** címke kell.

## 3. lépés: becsomagolás C++-ba

```cpp
std::string L1 = new_label();                       // minden címkéhez egy sor
$$ = new expression_descriptor(integer, std::string("") +   // utasításnál: $$ = new std::string(std::string("") +
        $3->expr_code +                             // gyerek kódja: NINCS idézőjel
        "push eax\n" +                              // asm sor: idézőjel + \n
        L1 + ":\n" +                                // címke kiírása
        "jne near " + L1 + "\n" +                   // ugrás címkére
        "mov [" + symbol_table[*$2].label + "], eax\n" +   // változó
        *$4 +                                       // utasítás(ok) kódja
        "");
delete $3;                                          // minden $N, amit felhasználtál (név, kifejezés, utasítás)
```
Kifejezésnél a típus az első paraméter: `integer` vagy `boolean` (pl. összehasonlítás → `boolean`).

---

## Kidolgozott példák (1 → 2 → 3)

### `min(a, b)`   ($3 = a, $5 = b)
| 1. Magyarul | 2. Assembly |
| --- | --- |
| számold ki b-t, tedd félre | `$5->expr_code` `push eax` |
| számold ki a-t (eax), vedd vissza b-t ebx-be | `$3->expr_code` `pop ebx` |
| ha eax ≤ ebx, ugorj VEGE-re (marad a) | `cmp eax, ebx` `jle near VEGE` |
| különben eax := b | `mov eax, ebx` |
| VEGE | `VEGE:` |
```cpp
std::string vege = new_label();
$$ = new expression_descriptor(integer, std::string("") +
        $5->expr_code + "push eax\n" +
        $3->expr_code + "pop ebx\n" +
        "cmp eax, ebx\n" + "jle near " + vege + "\n" +
        "mov eax, ebx\n" +
        vege + ":\n");
delete $3; delete $5;
```

### `repeat s until c;`   ($2 = s, $4 = c)
| 1. Magyarul | 2. Assembly |
| --- | --- |
| ELEJE | `ELEJE:` |
| futtasd a magot | `*$2` |
| számold ki a feltételt (al) | `$4->expr_code` |
| ha hamis, ugorj ELEJE-re | `cmp al, 1` `jne near ELEJE` |
```cpp
std::string eleje = new_label();
$$ = new std::string(std::string("") +
        eleje + ":\n" + *$2 +
        $4->expr_code + "cmp al, 1\n" + "jne near " + eleje + "\n");
delete $2; delete $4;
```

### `x >> y` (y-szor osztás 2-vel)   ($1 = x, $3 = y)
| 1. Magyarul | 2. Assembly |
| --- | --- |
| számold ki y-t, tedd félre | `$3->expr_code` `push eax` |
| számold ki x-et (eax), y → ecx | `$1->expr_code` `pop ecx` |
| ELEJE: ha ecx == 0, ugorj VEGE-re | `ELEJE:` `cmp ecx, 0` `je near VEGE` |
| eax := eax / 2 | `xor edx, edx` `mov ebx, 2` `div ebx` |
| ecx := ecx − 1, ugorj ELEJE-re | `dec ecx` `jmp ELEJE` |
| VEGE | `VEGE:` |

### `if c then s1 else s2 endif` (a kiinduló kódban így van – mintának)
| 1. Magyarul | 2. Assembly |
| --- | --- |
| számold ki c-t; ha hamis, ugorj KULONBEN-re | `$2->expr_code` `cmp al, 1` `jne near KULONBEN` |
| futtasd s1-et, ugorj VEGE-re | `*$4` `jmp VEGE` |
| KULONBEN: futtasd s2-t | `KULONBEN:` `*$6` |
| VEGE | `VEGE:` |

---

## A 4 alapforma – minden feladat ezek egyike

| Forma | Példák | Váz |
| --- | --- | --- |
| **egy gyerek + utasítás** | `int(r)`, `not`, `inc a`, `abs(x)` | `$2->expr_code` + valami `eax`-szel |
| **két gyerek** | `+`, `<=`, `max`, `min` | jobb → `push`, bal, `pop ebx`, művelet |
| **elágazás** | ternáris, `max`, `if` | feltétel, `cmp`, `jne near X`, ág1, `jmp VEGE`, `X:`, ág2, `VEGE:` |
| **ciklus** | `while`, `for`, `repeat`, `>>`, `duplicate` | `ELEJE:`, kilépési feltétel → `je/jne near VEGE`, mag, `jmp ELEJE`, `VEGE:` |

---

# Referencia

## Regiszterek
| Regiszter | Mire használjuk |
| --- | --- |
| `eax` | **integer eredmény** – minden integer kifejezés kódja ide teszi az értékét |
| `al` | **boolean eredmény** (az eax alsó bájtja) – 1 = true, 0 = false |
| `ebx` | a második operandus (a jobb oldal a `pop ebx` után) |
| `ecx` | számláló (ciklus, shift), tömbindex |
| `edx` | osztásnál: előtte nullázni kell, utána itt a maradék |
| `esp` | a verem teteje – csak `call` után: `add esp,4` |

## Utasítások
| Utasítás | Jelentés | Példa |
| --- | --- | --- |
| `mov a, b` | a := b | `mov eax, 5` · `mov eax, [label0]` · `mov [label0], eax` · `mov ecx, eax` |
| `push r` / `pop r` | verembe tesz / veremből kivesz | `push eax` … `pop ebx` |
| `add a, b` / `sub a, b` | a := a + b / a := a − b | `add eax, ebx` |
| `mul r` | eax := eax * r | `mul ebx` |
| `div r` | eax := (edx:eax) / r, edx := maradék | `xor edx, edx` + `div ebx` |
| `inc a` / `dec a` | a := a + 1 / a := a − 1 | `inc dword [label0]` · `dec ecx` |
| `neg a` | a := −a | `neg eax` |
| `and` `or` `xor` | bitenkénti és / vagy / kizáró vagy | `and al, bl` · `xor al, 1` (= not) · `xor eax, eax` (= 0) |
| `shl a, cl` / `shr a, cl` | balra / jobbra tolás cl bittel | `mov ecx, ebx` + `shr eax, cl` |
| `cmp a, b` | összehasonlítás (eredményt nem ír, csak „megjegyzi”) | `cmp eax, ebx` · `cmp al, 1` · `cmp ecx, 0` |
| `setX al` | al := 1, ha a `cmp` szerint X igaz, különben 0 | `sete al` |
| `jmp L` | feltétel nélküli ugrás | `jmp label5` |
| `jX near L` | ugrás, ha a `cmp` szerint X igaz | `jne near label5` |
| `call f` | függvényhívás | `call write_unsigned` |
| `L:` | címke (ugrási cél) | `label5:` |

**A feltételek (X) a `cmp a, b` után:**
| X | jelentés | ugrás | beállítás |
| --- | --- | --- | --- |
| e | a = b | `je` | `sete` |
| ne | a ≠ b | `jne` | `setne` |
| l | a < b | `jl` | `setl` |
| le | a ≤ b | `jle` | `setle` |
| g | a > b | `jg` | `setg` |
| ge | a ≥ b | `jge` | `setge` |

**I/O függvények (`io.c`):** `read_unsigned` / `read_boolean` (eredmény eax / al), `write_unsigned` / `write_boolean` (paraméter a veremben).

---

## Kötelező sablonok – ezeket MINDIG így

**① Két gyerek kiszámolása** (minden bináris művelet, max, min, intervallum…)
```cpp
$3->expr_code +  "push eax\n" +       // jobb → eax → félre
$1->expr_code +  "pop ebx\n" +        // bal → eax, jobb → ebx
/* művelet eax és ebx között */
```

**② Feltétel vizsgálata** (if, while, repeat, ternáris – a feltétel boolean, al-ben)
```cpp
$2->expr_code + "cmp al, 1\n" + "jne near " + L + "\n"     // ha HAMIS, ugorj L-re
```

**③ Címke** – minden ugrási célnak új:
```cpp
std::string L = new_label();     // az akció elején
... L + ":\n" ...                // ahol a címke áll
... "jmp " + L + "\n" ...        // ahonnan ugrasz
```

**④ Ciklus váza**
```cpp
eleje + ":\n" +
/* kilépési feltétel → "je/jne/jg near " + vege + "\n" */
/* mag */
"jmp " + eleje + "\n" +
vege + ":\n"
```

**⑤ Mentés `call` / gyerekkód köré** – ami az eax-ben, ecx-ben van és kell még:
```cpp
"push ecx\n" + /* call vagy *$2 */ + "pop ecx\n"
```

**⑥ Osztás előtt** mindig `"xor edx, edx\n"`.

**⑦ Memória-operandus** regiszter nélkül: `dword` kell → `"inc dword [" + L + "]\n"`, `"cmp dword [" + L + "], eax\n"`.

**⑧ Kiírás / beolvasás**
```cpp
/* integer kiírás */ $3->expr_code + "push eax\n" + "call write_unsigned\n" + "add esp,4\n"
/* beolvasás */      "call read_unsigned\n" + "mov [" + L + "], eax\n"
```

**⑨ C++ szabályok**
- a lánc eleje: `std::string("") +`
- asm sor: `"...\n"`; gyerek kód: `$N->expr_code` (kifejezés) vagy `*$N` (utasítás)
- kifejezés: `$$ = new expression_descriptor(integer | boolean, ...)`; utasítás: `$$ = new std::string(...)`
- a végén `delete $N` minden felhasznált névre, kifejezésre, utasításra
