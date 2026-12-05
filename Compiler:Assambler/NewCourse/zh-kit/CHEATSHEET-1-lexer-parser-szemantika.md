# Cheatsheet 1 – Lexer + parser (+ szemantika)
Fájlonként: **mit, hova, mikor**. Példák a kiinduló fájlok stílusában.

---

## `while.l`

```
%option noyywrap c++ yylineno
%{ ... %}
DIGIT  [0-9]                    ← IDE: saját név egy regexhez (ritkán kell)
...
%%
program     return Parser::T_PROGRAM;
...
">>"        return Parser::T_SHIFT;  ← IDE ①: új KULCSSZÓ és OPERÁTOR/JEL
")"         return Parser::T_CLOSE;
{DIGIT}+    return Parser::T_NUM;
true / false ...
                                     ← IDE ②: új LITERÁL (regex)
"#".*\n     // komment
{LETTER}(...)*  return Parser::T_ID;    ← ez maradjon az ①② UTÁN
{WS}+       // szóköz
.  { Lexical error }                    ← ez mindig az utolsó
%%
```

| Mikor | Mit írsz | Hova |
| --- | --- | --- |
| új kulcsszó (`real`, `for`, `in`) | `real        return Parser::T_REAL;` | ① |
| új operátor/jel (`<=`, `..`, `[`, `,`, `?`) | `"<="        return Parser::T_LE;` | ①, a rövidebb párja (`"<"`) ELÉ |
| új literál (`18,25`, `"abc"`, `'a'`, `12:30`) | `(0\|[1-9]{DIGIT}*),({DIGIT}*[1-9])?   return Parser::T_REAL_LIT;` | ② |
| a hibás literál-alak legyen LEXICAL ERROR | `{DIGIT}+,{DIGIT}*  { std::cerr << "Line " << lineno() << ": Lexical error." << std::endl; exit(1); }` | ②, a helyes literál UTÁN |

**Szabály:** a leghosszabb illeszkedés nyer; egyforma hossznál a fájlban előbb álló.

**Regex:**
```
"abc"  szó szerint        [0-9] [a-z] [^\n]  halmaz / negált      \.  \*  pont, csillag szó szerint
r*  0+     r+  1+     r?  opcionális     r{4} pontosan 4     r{2,5}     (a|b) vagy
\"[^\"\n]*\"   szöveg "..."          '[^'\n]'   karakter 'a'          ([01][0-9]|2[0-3]):[0-5][0-9]   idő
```

---

## `while.y`

```
%baseclass-preinclude ...
%lsp-needed
(%union { ... })                ← csak a kódgeneráló változatban, lásd Cheatsheet 2
%token T_PROGRAM T_BEGIN T_END
...
%token T_ID                     ← IDE ①: minden új token (%token T_REAL T_REAL_LIT)

%left T_OR T_AND                ← IDE ②: új bináris operátor (%left), a megfelelő erősségű sorba
%left T_EQ                        fent = gyenge, lent = erős
%left T_LESS T_GR
%left T_ADD T_SUB
%left T_MUL T_DIV T_MOD
%nonassoc T_NOT
%%
program:      ...
declarations: ...
declaration:  ...               ← IDE ③: új típus / deklaráció-forma
statements:   ...
statement:    ...               ← IDE ④: új utasítás (vagy módosító)
assignment / read / write       ← IDE ⑤: új értékadás- / beolvasás-forma
branch:       ...
loop:         ...               ← IDE ⑥: új ciklus
expression:   ...               ← IDE ⑦: új literál, függvény, operátor, indexelés
```

Egy ág mindig így néz ki (a `|` választja el az ágakat, a szabály `;`-vel zárul):
```
|
    T_REAL T_ID T_SEMICOLON
    {
        std::cout << "declaration -> T_REAL T_ID T_SEMICOLON" << std::endl;
    }
```

| Mikor | Hova | Mit írsz (a jobb oldal) |
| --- | --- | --- |
| új típus `real r;` | ③ `declaration` | `T_REAL T_ID T_SEMICOLON` |
| több változó `integer a, b;` | ③ + új szabály | `T_INTEGER id_list T_SEMICOLON` · `id_list: T_ID \| T_ID T_COMMA id_list ;` |
| kezdőérték `integer a = 5;` | ③ | `T_INTEGER T_ID T_EQ expression T_SEMICOLON` |
| tömb `integer array a[10];` | ③ | `T_INTEGER T_ARRAY T_ID T_SOPEN T_NUM T_SCLOSE T_SEMICOLON` |
| új utasítás `inc a;` | ④ `statement` | `T_INC T_ID T_SEMICOLON` |
| módosító `duplicate s` | ④ `statement` | `T_DUPLICATE statement` |
| párhuzamos `[s1 \|\| s2];` | ④ + új szabály | `T_SOPEN simple T_PAR simple T_SCLOSE T_SEMICOLON` (`simple` = pontosvessző nélküli utasítás) |
| `arr[i] := e;` | ⑤ `assignment` | `T_ID T_SOPEN expression T_SCLOSE T_ASSIGN expression T_SEMICOLON` |
| szimultán `x,y := 1,2;` | ⑤ + új szabály | `T_ID T_COMMA sim T_COMMA expression T_SEMICOLON` · `sim: T_ID T_ASSIGN expression \| T_ID T_COMMA sim T_COMMA expression ;` |
| `repeat s until c;` | ⑥ `loop` | `T_REPEAT statements T_UNTIL expression T_SEMICOLON` |
| `for i := a to b do s done` | ⑥ `loop` | `T_FOR T_ID T_ASSIGN expression T_TO expression T_DO statements T_DONE` |
| literál `18,25` | ⑦ `expression` | `T_REAL_LIT` |
| függvény `int(r)`, `max(a,b)` | ⑦ | `T_INT T_OPEN expression T_CLOSE` · `T_MAX T_OPEN expression T_COMMA expression T_CLOSE` |
| bináris op. `a <= b` | ⑦ + ② | `expression T_LE expression` + `%left T_LESS T_GR T_LE` |
| ternáris `(c ? a : b)` | ⑦ | `T_OPEN expression T_QUESTION expression T_COLON expression T_CLOSE` |
| intervallum `x in [a .. b]` | ⑦ + ② | `expression T_IN T_SOPEN expression T_DOTDOT expression T_SCLOSE %prec T_IN` + `%left T_IN` |
| indexelés `a[i]`, tuple `a.1` | ⑦ | `T_ID T_SOPEN expression T_SCLOSE` · `T_ID T_DOT T_NUM` |

**`%prec T_X`**: ha a szabály NEM operátorral végződik (pl. `]`-vel), de operátorként kell viselkednie → a szabály a `T_X` precedenciáját kapja (különben conflict).

---

## Szemantika (csak a kódgeneráló változatban) – az akció ELEJÉRE

```cpp
// deklarált-e (név: $2)
if( symbol_table.count(*$2) == 0 ) { std::stringstream ss; ss << "Undeclared variable: " << *$2 << std::endl; error( ss.str().c_str() ); }
// újradeklarált-e (deklarációban, név: $2)
if( symbol_table.count(*$2) > 0 )  { std::stringstream ss; ss << "Re-declared variable: " << *$2 << std::endl; error( ss.str().c_str() ); }
// típus (pl. mindkét oldal integer)
if( $1->expr_type != integer || $3->expr_type != integer ) { std::stringstream ss; ss << get_line_number() << ": Type error." << std::endl; error( ss.str().c_str() ); }
```

| Ellenőrzés | Feltétel |
| --- | --- |
| változó típusa | `symbol_table[*$2].decl_type != integer` |
| két kifejezés egyezik | `$1->expr_type != $3->expr_type` |
| feltétel boolean | `$2->expr_type != boolean` |

---

## Hibák

| Hiba | Ok → javítás |
| --- | --- |
| `'T_X' is not a member of 'Parser'` | nincs `%token T_X` |
| `conflicts` (FIGYELEM a tesztelőben) | hiányzó `%left` / `%prec`, vagy két szabály ugyanazt fogadja el |
| LEXICAL ERROR a `.ok`-on | nincs szabály a `.l`-ben, vagy a kulcsszó a `T_ID` után van |
| SYNTAX ERROR a `.ok`-on | a szabály nem egyezik a teszt sorával (token sorrend, `;`) |
| a hibás teszt nem LEXICAL, hanem SYNTAX | a literál regexe túl engedékeny / hiányzik a hibás-alak szabály |
