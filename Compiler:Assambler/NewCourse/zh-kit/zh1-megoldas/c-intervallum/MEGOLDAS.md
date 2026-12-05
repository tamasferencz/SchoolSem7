# c) Intervallum – megoldás

| Réteg | Mi került bele |
| --- | --- |
| lexer | `in` → `T_IN`, `..` → `T_DOTDOT`, `[` → `T_SOPEN`, `]` → `T_SCLOSE` |
| parser – precedencia | `%left T_IN` a `T_EQ` és a `T_LESS T_GR` sor között (összehasonlítás erősségű) |
| parser – kifejezés | `expression T_IN T_SOPEN expression T_DOTDOT expression T_SCLOSE %prec T_IN` |

**Miért kell a `%left T_IN` és a `%prec T_IN`?**
- `x + 1 in [..]` → a `+` erősebb, előbb `(x + 1)`, utána `in`. Ehhez kell a `T_IN` precedencia.
- A szabály utolsó tokenje a `T_SCLOSE`, aminek nincs precedenciája, ezért a bisonc++ nem tudná eldönteni,
  hogy pl. `x in [1..10] and true` esetén redukáljon-e. A `%prec T_IN` a szabálynak a `T_IN` precedenciáját adja → nincs conflict.

Hibás: hiányzó határ / szögletes zárójel → SYNTAX ERROR; egyetlen pont (`1 . 10`) → LEXICAL ERROR.
