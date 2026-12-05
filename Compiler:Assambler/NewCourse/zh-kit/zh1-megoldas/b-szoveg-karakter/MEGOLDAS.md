# b) Szöveg és karakter típus – megoldás

| Réteg | Mi került bele |
| --- | --- |
| lexer – kulcsszavak | `string` → `T_STRING`, `char` → `T_CHAR`, `length` → `T_LENGTH` |
| lexer – szöveg literál | `\"[^\"\n]*\"` → `T_STRING_LIT` (idézőjelek között bármi, kivéve idézőjel és sorvége) |
| lexer – karakter literál | `'[^'\n]'` → `T_CHAR_LIT` (pontosan egy karakter) |
| parser – deklaráció | `T_STRING T_ID T_SEMICOLON`, `T_CHAR T_ID T_SEMICOLON` |
| parser – kifejezés | `T_STRING_LIT`, `T_CHAR_LIT`, `T_LENGTH T_OPEN expression T_CLOSE` |

**A konkatenáció (`+`) nem igényel új szabályt**: a meglévő `expression T_ADD expression` lefedi.
Hogy csak szövegre/karakterre és csak értékadásban használható, az szemantika – ebben a ZH-ban nem kellett.

Hibás esetek: lezáratlan szöveg (`"abc` + sorvége), két karakter aposztrófok között (`'ab'`), üres karakter (`''`)
→ egyik literál-szabály sem illeszkedik, a `"` vagy `'` az alapértelmezett `.` szabályra esik → LEXICAL ERROR.
