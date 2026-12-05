# 02. Függvény: `min(a, b)`
*(mind a négy réteg a te dolgod, mint a ZH-n)*

`min(a, b)` – a kisebbik.
- Szemantika: mindkét paraméter integer, az eredmény integer.

**Ezt gyakorlod:** kétparaméteres szabály (vessző-token), címke és feltételes ugrás.
Várt kimenet: `3 2`.

## Lépések
- [ ] **Lexer** – `while.l` + `%token` / `%left` → `Cmd+Shift+B`: lefordul?
- [ ] **Parser** – új szabály helyőrzővel → lefordul, a `.ok` nem ad SYNTAX ERROR-t?
- [ ] **Szemantika** – a hibás tesztek a jó hibát adják?
- [ ] **Kód** – *ZH: osszes teszt*: minden PASS?

**Tipp:** CHEATSHEET-2: Max (jge helyett jle)

**Megoldás** (csak a végén!): `peldak/min/while.y` – keress rá: `=====`
