# Műveletek → assembly (kikereső)

Minden bináris műveletnél ez az eleje (bal → `eax`, jobb → `ebx`):
```cpp
$3->expr_code + "push eax\n" + $1->expr_code + "pop ebx\n" + /* ITT AZ UTASÍTÁS A TÁBLÁBÓL */
```

## Összehasonlítás → eredmény **boolean** (`al`)
Mindig 2 sor: `cmp eax, ebx` + a táblázatbeli `set...`

| Nyelvben | Jelentés | Utasítás | Angolul (innen a név) |
| --- | --- | --- | --- |
| `a = b` | egyenlő | `sete al` | set if **e**qual |
| `a != b` / `a <> b` | nem egyenlő | `setne al` | set if **n**ot **e**qual |
| `a < b` | kisebb | `setl al` | set if **l**ess |
| `a <= b` | kisebb vagy egyenlő | `setle al` | set if **l**ess or **e**qual |
| `a > b` | nagyobb | `setg al` | set if **g**reater |
| `a >= b` | nagyobb vagy egyenlő | `setge al` | set if **g**reater or **e**qual |

```cpp
"cmp eax, ebx\n" + "setle al\n"          // példa: a <= b
```

## Aritmetika → eredmény **integer** (`eax`)

| Nyelvben | Utasítás(ok) | Megjegyzés |
| --- | --- | --- |
| `a + b` | `add eax, ebx` | |
| `a - b` | `sub eax, ebx` | |
| `a * b` | `mul ebx` | |
| `a div b` | `div ebx` | a lánc ELEJÉRE `xor edx, edx` |
| `a mod b` | `div ebx` + `mov eax, edx` | a lánc ELEJÉRE `xor edx, edx` |
| `a >> b` | `mov ecx, ebx` + `shr eax, cl` | jobbra tolás (= osztás 2-hatvánnyal) |
| `a << b` | `mov ecx, ebx` + `shl eax, cl` | balra tolás (= szorzás 2-hatvánnyal) |
| `a & b` / `a \| b` / `a ^ b` (bitek) | `and eax, ebx` / `or eax, ebx` / `xor eax, ebx` | |

## Logikai → eredmény **boolean** (`al`)
Itt `push ax` / `pop bx` és `al`, `bl` (boolean = 1 bájt):

| Nyelvben | Utasítás |
| --- | --- |
| `a and b` | `and al, bl` |
| `a or b` | `or al, bl` |
| `a xor b` | `xor al, bl` |
| `not a` (egy gyerek) | `xor al, 1` |

## Egy gyerekes (a gyerek: `$2->expr_code` → eax)

| Nyelvben | Utasítás(ok) |
| --- | --- |
| `-a` | `neg eax` |
| `a + 1` / `a - 1` | `inc eax` / `dec eax` |
| `a * 2` | `shl eax, 1` |
| `a / 2` | `shr eax, 1` |
| `abs(a)` | `cmp eax, 0` + `jge near L` + `neg eax` + `L:` |

## Feltételes UGRÁS (ciklus, if, min/max): `cmp` + `j...`
Ugyanaz a rövidítés, csak `set` helyett `j` (**j**ump):

| Feltétel | Ugrás | | Feltétel | Ugrás |
| --- | --- | --- | --- | --- |
| = | `je near L` | | ≠ | `jne near L` |
| < | `jl near L` | | ≤ | `jle near L` |
| > | `jg near L` | | ≥ | `jge near L` |
| boolean igaz (`al` = 1) | `cmp al, 1` + `je near L` | | boolean hamis | `cmp al, 1` + `jne near L` |
| ecx = 0 | `cmp ecx, 0` + `je near L` | | mindig | `jmp L` |

**Rövidítések:** e = equal (egyenlő), n = not (nem), l = less (kisebb), g = greater (nagyobb).
Ezekből rakod össze: `l` + `e` = `le` (kisebb-egyenlő), `n` + `e` = `ne` (nem egyenlő).
