# Cheatsheet 2 – Szemantika + kódgenerálás
Fájlonként: **mit, hova, mikor**. A `while.l` ugyanaz, mint a Cheatsheet 1-ben. Kész példák: `peldak/` (keresés: `=====`).

---

## `semantics.h`

```cpp
enum type { integer, boolean };      ← IDE: új TÍPUS (pl. real) – ritka
struct expression_descriptor { type expr_type; std::string expr_code; ... };   ← nem kell hozzányúlni
struct var_data {
    int decl_row; type decl_type; std::string label;
                                     ← IDE: új VÁLTOZÓ-TULAJDONSÁG (const, tömb)
    var_data(int i, type t, std::string l) {...}
};
```
Mikor: const, tömb, „kapott-e már értéket” → mező + alapértelmezett paraméter:
```cpp
bool is_const; bool assigned; bool is_array; int size;
var_data() : is_const(false), assigned(false), is_array(false), size(1) {}
var_data(int i, type t, std::string l, bool c = false, bool arr = false, int s = 1)
{ decl_row = i; decl_type = t; label = l; is_const = c; assigned = false; is_array = arr; size = s; }
```

## `Parser.ih`

```cpp
inline int Parser::lex() {
    ...
    if ( ret == T_ID )   VALUE_VAR.name = new std::string(token_text);
    if ( ret == T_NUM )  VALUE_VAR.name = new std::string(token_text);
                                     ← IDE: új token, aminek a SZÖVEGE kell (új literál)
```
+ a `while.y`-ban: `%token <name> T_REAL_LIT`

---

## `while.y`

```
%union { std::string *name; std::string *code; expression_descriptor *expr_desc; }
%type <expr_desc> expression
%type <code> statement statements assignment read write branch loop
                                     ← IDE ①: új nemterminális, ami KÓDOT ad (for_loop, declaration declarations)
%token ...                           ← IDE ②: új tokenek (értékkel: %token <name> T_X)
%left ...                            ← IDE ③: új operátor
%%
program:      { kiírja: extern, .bss, main:, $5, ret }      ← IDE ④: .bss foglalás / induló kód
declarations / declaration           ← IDE ⑤: új deklaráció
statement                            ← IDE ⑥: új utasítás ($$ = $1 vagy saját kód)
assignment / read / write            ← IDE ⑦
loop                                 ← IDE ⑧: új ciklus
expression                           ← IDE ⑨: új kifejezés
```

### Akció-váz
```cpp
// KIFEJEZÉS (expression ág)                      // UTASÍTÁS (statement/loop/assignment ág)
{                                                 {
    /* szemantika: if(...) error(...) */              /* szemantika */
    $$ = new expression_descriptor(integer,           $$ = new std::string(std::string("") +
        std::string("") + /* kód */);                     /* kód */);
    delete $1; delete $3;                             delete $2; delete $4;
}                                                 }
```
- Gyerek kódja: `$1->expr_code`, típusa: `$1->expr_type`; utasításé: `*$2`; név: `*$1`; címke: `symbol_table[*$1].label`
- Új címke: `std::string l = new_label();` → a kódban `l + ":\n"`, ugrás `"jmp " + l + "\n"`
- Helyőrző, amíg nincs kód: `$$ = new expression_descriptor(integer, "");` / `$$ = new std::string("");`

---

### ④ `program` – mikor kell módosítani
```cpp
for(...) {
    if(v.second.is_array) std::cout << v.second.label << ": resd " << v.second.size << std::endl;   // tömb
    else if(v.second.decl_type == integer) ... ": resd 1"
    else if(v.second.decl_type == boolean) ... ": resb 1"
}
std::cout << "main:" << std::endl;
std::cout << *$3 << std::endl;     // kezdőértékek (ha a declarations kódot ad) + delete $3;
std::cout << *$5 << std::endl;
```

### ⑤ deklaráció
```cpp
T_INTEGER T_ID T_SEMICOLON                                   // meglévő
    symbol_table[*$2] = var_data( get_line_number(), integer, new_label() );
T_CONST T_INTEGER T_ID T_SEMICOLON                           // const → 4. param true
    symbol_table[*$3] = var_data( get_line_number(), integer, new_label(), true );
T_INTEGER T_ARRAY T_ID T_SOPEN T_NUM T_SCLOSE T_SEMICOLON    // tömb → méret: std::stoi(*$5)
    symbol_table[*$3] = var_data( get_line_number(), integer, new_label(), false, true, std::stoi(*$5) );
T_INTEGER T_ID T_EQ expression T_SEMICOLON                   // kezdőérték → a deklaráció KÓDOT ad
    symbol_table[*$2] = var_data( get_line_number(), integer, new_label() );
    $$ = new std::string( $4->expr_code + "mov [" + symbol_table[*$2].label + "], eax\n" );
    // + %type <code> ... declaration declarations; MINDEN ágban $$; declarations: *$1 + *$2; program: *$3
```

### ⑥ ⑦ ⑧ utasítások
```cpp
// inc a;                        (statement)
"inc dword [" + symbol_table[*$2].label + "]\n"

// arr[i] := e;                  (assignment)  $3 index, $6 érték
$6->expr_code + "push eax\n" + $3->expr_code + "mov ecx, eax\n" + "pop eax\n" + "mov [" + L + "+4*ecx], eax\n"

// read(arr[i]);                 (read)        $5 index
$5->expr_code + "push eax\n" + "call read_unsigned\n" + "pop ecx\n" + "mov [" + L + "+4*ecx], eax\n"

// for i := e1 to e2 do s done   (loop)        V = symbol_table[*$2].label
$4->expr_code + "mov [" + V + "], eax\n" +
start + ":\n" + $6->expr_code + "cmp dword [" + V + "], eax\n" + "jg near " + end + "\n" +
*$8 + "inc dword [" + V + "]\n" + "jmp " + start + "\n" + end + ":\n"

// repeat s until c;             (loop)
start + ":\n" + *$2 + $4->expr_code + "cmp al, 1\n" + "jne near " + start + "\n"

// duplicate s                   (statement)   – ciklussal, NEM kétszer bemásolva (dupla címke!)
"mov ecx, 2\n" + start + ":\n" + "cmp ecx, 0\n" + "je near " + end + "\n" +
"push ecx\n" + *$2 + "pop ecx\n" + "dec ecx\n" + "jmp " + start + "\n" + end + ":\n"
```

### ⑨ kifejezések (eredmény: integer → `eax`, boolean → `al`)
```cpp
// bináris:  jobb → verem, bal → eax, jobb → ebx, művelet
$3->expr_code + "push eax\n" + $1->expr_code + "pop ebx\n" + "add eax, ebx\n"
```
| Művelet | utolsó sor(ok) | Eredmény |
| --- | --- | --- |
| `+ - *` | `add eax, ebx` · `sub eax, ebx` · `mul ebx` | integer |
| `div` `mod` | elejére `xor edx, edx`; `div ebx` (mod: + `mov eax, edx`) | integer |
| `< > = <= >= !=` | `cmp eax, ebx` + `setl` `setg` `sete` `setle` `setge` `setne` `al` | boolean |
| `and or` | `push ax`/`pop bx`, `and al, bl` · `or al, bl` | boolean |

```cpp
// x >> y   (ciklus)
$3->expr_code + "push eax\n" + $1->expr_code + "pop ecx\n" +
start + ":\n" + "cmp ecx, 0\n" + "je near " + end + "\n" +
"xor edx, edx\n" + "mov ebx, 2\n" + "div ebx\n" + "dec ecx\n" + "jmp " + start + "\n" + end + ":\n"

// max(a, b) / min(a, b)        (min: jle)
$5->expr_code + "push eax\n" + $3->expr_code + "pop ebx\n" +
"cmp eax, ebx\n" + "jge near " + l + "\n" + "mov eax, ebx\n" + l + ":\n"

// (c ? a : b)                  típus: $4->expr_type
$2->expr_code + "cmp al, 1\n" + "jne near " + els + "\n" + $4->expr_code + "jmp " + end + "\n" +
els + ":\n" + $6->expr_code + end + ":\n"

// arr[i]
$3->expr_code + "mov ecx, eax\n" + "mov eax, [" + L + "+4*ecx]\n"
```

---

## Assembly mini
| | |
| --- | --- |
| `mov eax, [L]` / `mov [L], eax` | változó olvasás / írás (boolean: `al`) |
| `push eax` / `pop ebx` | verembe / veremből (mindig párban!) |
| `cmp a, b` + `je jne jg jge jl jle near L` | feltételes ugrás |
| `inc dword [L]`, `cmp dword [L], eax` | memóriánál `dword` kell |
| `call f` | utána `eax ecx edx` elveszhet → amit meg kell tartani: `push`/`pop` köré |

## Hibák
| Hiba | Javítás |
| --- | --- |
| `invalid operands ... const char` | a lánc elejére `std::string("") +` |
| `$$ ... has no type` | `%type <code>` sorba felvenni |
| `./while` Segmentation fault | valamelyik ágból hiányzik `$$ = new ...` |
| nasm `symbol ... undefined` | címke nincs kiírva (`+ l + ":\n"`) / változó nincs a `.bss`-ben |
| nasm `label ... redefined` | kód kétszer bemásolva → ciklus |
| nasm `operation size not specified` | `dword [L]` |
| ROSSZ KIMENET | operandus-sorrend (bal = eax, jobb = ebx); div előtt `xor edx, edx` |
| TIMEOUT | `call` elrontotta az `ecx`-et → `push ecx` / `pop ecx` |
