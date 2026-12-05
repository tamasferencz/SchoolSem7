# a) Valós típus – megoldás

| Réteg | Mi került bele |
| --- | --- |
| lexer – kulcsszavak | `real` → `T_REAL`, `int` → `T_INT`, `frac` → `T_FRAC` (a T_ID elé) |
| lexer – literál | `(0\|[1-9]{DIGIT}*),({DIGIT}*[1-9])?` → `T_REAL_LIT` |
| lexer – hibás alak | `{DIGIT}+,{DIGIT}*` → Lexical error (a helyes szabály UTÁN!) |
| parser – deklaráció | `T_REAL T_ID T_SEMICOLON` |
| parser – kifejezés | `T_REAL_LIT`, `T_INT T_OPEN expression T_CLOSE`, `T_FRAC T_OPEN expression T_CLOSE` |

**Miért kell a hibás-alak szabály?** Enélkül a `12,360000` → `12,36` (valós) + `0000` (szám) lenne, ami csak SYNTAX ERROR.
A hibás szabály a teljes `12,360000`-ra illeszkedik, ami hosszabb, ezért az nyer → LEXICAL ERROR.
Helyes literálnál (`18,25`) mindkét szabály ugyanolyan hosszan illeszkedik → a korábbi (helyes) nyer.

| Literál | Eredmény |
| --- | --- |
| `18,25` `100,` `32,008` `0,15` `0,` | T_REAL_LIT |
| `0012,36` (vezető nulla) | hibás-alak szabály → LEXICAL ERROR |
| `,55` (nincs egészrész) | `,` → alapértelmezett `.` szabály → LEXICAL ERROR |
| `12,360000` `3,0` (záró nulla) | hibás-alak szabály → LEXICAL ERROR |
