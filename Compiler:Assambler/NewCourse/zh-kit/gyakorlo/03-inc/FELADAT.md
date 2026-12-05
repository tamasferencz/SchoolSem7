# 03. Új utasítás: `inc a;`
*(mind a négy réteg a te dolgod, mint a ZH-n)*

`inc a;` – az `a` változót 1-gyel növeli.
- Szemantika: `a` deklarált és integer.

**Ezt gyakorlod:** új `statement` ág, szimbólumtábla (`symbol_table`, `label`), memória-operandus.
Várt kimenet: `7`.

## Lépések
- [ ] **Lexer** – `while.l` + `%token` / `%left` → `Cmd+Shift+B`: lefordul?
- [ ] **Parser** – új szabály helyőrzővel → lefordul, a `.ok` nem ad SYNTAX ERROR-t?
- [ ] **Szemantika** – a hibás tesztek a jó hibát adják?
- [ ] **Kód** – *ZH: osszes teszt*: minden PASS?

**Tipp:** CHEATSHEET-1: Deklarált-e; CHEATSHEET-2: Szabályok (dword)

**Megoldás** (csak a végén!): `peldak/inc/while.y` – keress rá: `=====`
