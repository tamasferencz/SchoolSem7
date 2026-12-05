# Gyorstalpaló

## Hogyan működik a fordító (2 perc)

```
forrásprogram ──► while.l (lexer) ──► tokenek ──► while.y (parser + akciók) ──► assembly ──► nasm + gcc ──► futtatható
                  "<=" → T_LE                     szabály illeszkedik →
                                                  { szemantika + kód }
```

- **Lexer** (`while.l`): a szöveget tokenekre vágja (`write` → `T_WRITE`, `<=` → `T_LE`).
- **Parser** (`while.y`): a tokenekből szabályokat ismer fel. Minden szabályhoz tartozik egy `{ }` akció.
- **Az akcióban** két dolog történik: **szemantika** (jók-e a típusok, deklarált-e a változó), és **kód** (assembly szöveg összerakása).
- A gyerek szabályok kódja `$1`, `$3` stb. néven érhető el, a sajátodat a `$$`-ba teszed.

---

## Végigvezetett feladat: `<=` operátor (`gyakorlo/01-kisebb-egyenlo`)

Nyisd meg VS Code-ban a `gyakorlo/01-kisebb-egyenlo/tests/01.ok`-t:
```
write(3 <= 5);    → true
write(5 <= 3);    → false
write(a <= 4);    → true    (a = 4)
```

### 0. Indulás
`Cmd+Shift+B` a `01.ok`-on → **SYNTAX ERROR**: a lexer a `<=`-t még két külön tokenre vágja (`<` és `=`), és ilyen sorrendet egy szabály sem fogad el. Ez így rendben van, innen indulunk.

### 1. Lexer
`while.l`, a `"<"` sor **elé** (a hosszabb jel előre):
```
"<="        return Parser::T_LE;
```
`while.y`, a precedencia-sorok közül a `<` sorához (ugyanaz a precedencia):
```
%left T_LESS T_GR T_LE
```
`Cmd+Shift+B` → még mindig **SYNTAX ERROR**, de már más okból: a `T_LE` token megvan, csak nincs szabály, ami használná.

### 2. Parser
`while.y`, az `expression:` szabály egyik ága után (pl. a `T_GR` ág után) egy új ág, **helyőrzővel**:
```
|
    expression T_LE expression
    {
        $$ = new expression_descriptor(boolean, "");
    }
```
`Cmd+Shift+B` → lefordul, és nincs SYNTAX ERROR. Még nem ír ki jót, mert üres a kód.

### 3. Szemantika
A helyőrző **elé**: mindkét oldal integer legyen (a `T_LESS` ágból bemásolható):
```cpp
        if($1->expr_type != integer || $3->expr_type != integer)
        {
           std::stringstream ss;
           ss << get_line_number() << ": Type error." << std::endl;
           error( ss.str().c_str() );
        }
```
*ZH: osszes teszt* → a `01.semantic-error` már **PASS**.

### 4. Kód
A helyőrző helyére. A `T_LESS` ág kódja, csak `setl` helyett `setle`:
```cpp
        $$ = new expression_descriptor(boolean, std::string("") +
                $3->expr_code +        // jobb oldal → eax
                "push eax\n" +         // félreteszi
                $1->expr_code +        // bal oldal → eax
                "pop ebx\n" +          // ebx = jobb oldal
                "cmp eax, ebx\n" +     // összehasonlítás
                "setle al\n");         // al = 1, ha bal <= jobb
        delete $1;
        delete $3;
```
*ZH: osszes teszt* → **OSSZESEN: 3/3 PASS**. Kész!

Nézd meg, mit generáltál: nyisd meg a `01.ok`-t → *Tasks: Run Task* → **ZH: generalt assembly ennel a tesztnel**.

---

## A mintázat, ami minden feladatban ugyanaz

| Lépés | Mit csinálsz | Mit látsz utána |
| --- | --- | --- |
| 0 | futtatás a változatlan kódon | LEXICAL vagy SYNTAX ERROR |
| 1 lexer | token a `.l`-be + `%token`/`%left` | SYNTAX ERROR (vagy lefordul) |
| 2 parser | szabály helyőrzővel | lefordul, nincs SYNTAX ERROR |
| 3 szemantika | `if (...) error(...)` | a hibás tesztek PASS |
| 4 kód | assembly a `$$`-ba | minden teszt PASS |

**Lopj a meglévő kódból!** Szinte minden új elemnek van egy „rokona” a kiinduló `while.y`-ban:

| Új elem | Rokona a kiinduló kódban |
| --- | --- |
| bináris operátor | `expression T_ADD expression`, `T_LESS` |
| függvény, ternáris | `T_NOT expression`, az `if` (`branch`) címkéi |
| új utasítás | `assignment`, `read` |
| új ciklus | `loop` (while) |
| új deklaráció | `declaration` (`T_INTEGER T_ID T_SEMICOLON`) |

---

## Tanulási útvonal

| # | Feladat | Ezt tanulod |
| --- | --- | --- |
| 01 | `<=` | a 4 réteg (fent végigvezetve) |
| 02 | `min(a, b)` | vessző-token, címke, feltételes ugrás |
| 03 | `inc a;` | új utasítás, szimbólumtábla |
| 04 | `x >> y` | ciklus egy kifejezésben |
| 05 | `repeat … until` | új ciklus |
| 06 | `const` | `var_data` bővítése (csak szemantika) |
| 07 | `for` | új nemterminális, sok `$N` |
| 08 | alapértelmezett érték | a `program` szabály módosítása |
| 09 | tömb | a legnagyobb: `.bss`, indexelés |
| 10 | ternáris | if-else kifejezésként |
| 11 | duplicate | rekurzív utasítás |

Minden feladat mappájában van egy `FELADAT.md` a leírással, a várt kimenettel és egy tippel. A megoldás a `peldak/` azonos nevű mappájában van, de **csak akkor nézd meg, ha elakadtál, vagy kész vagy**.
