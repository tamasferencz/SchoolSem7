# 04. Shift: `x >> y` (órai feladat, lexer + parser adott)
*(a lexer és a parser váza adott, az üres `{ }` blokkokat kell kitölteni)*

`x >> y` – x-et y-szor elosztja 2-vel.
- Szemantika: két integer → integer.
- Kód: ciklus, ami y-szor elvégzi a `div 2`-t.

**Ezt gyakorlod:** ciklus kifejezésen belül, számláló regiszter (`ecx`).
Várt kimenet: bemenet `100` → `12`.

## Lépések
- [ ] **Lexer** – `while.l` + `%token` / `%left` → `Cmd+Shift+B`: lefordul?
- [ ] **Parser** – új szabály helyőrzővel → lefordul, a `.ok` nem ad SYNTAX ERROR-t?
- [ ] **Szemantika** – a hibás tesztek a jó hibát adják?
- [ ] **Kód** – *ZH: osszes teszt*: minden PASS?

**Tipp:** CHEATSHEET-2: Shift ciklussal

**Megoldás** (csak a végén!): `peldak/shift/while.y` – keress rá: `=====`
