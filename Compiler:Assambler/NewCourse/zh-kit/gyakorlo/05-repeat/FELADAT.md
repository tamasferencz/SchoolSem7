# 05. Ciklus: `repeat ... until c;`
*(mind a négy réteg a te dolgod, mint a ZH-n)*

A magot legalább egyszer lefuttatja, és addig ismétli, amíg a feltétel igaz nem lesz.
- Szemantika: a feltétel boolean.

**Ezt gyakorlod:** új ciklus a `loop` szabályban, visszaugrás címkére.
Várt kimenet: `1 2 3`.

## Lépések
- [ ] **Lexer** – `while.l` + `%token` / `%left` → `Cmd+Shift+B`: lefordul?
- [ ] **Parser** – új szabály helyőrzővel → lefordul, a `.ok` nem ad SYNTAX ERROR-t?
- [ ] **Szemantika** – a hibás tesztek a jó hibát adják?
- [ ] **Kód** – *ZH: osszes teszt*: minden PASS?

**Tipp:** CHEATSHEET-2: Repeat-until

**Megoldás** (csak a végén!): `peldak/repeat/while.y` – keress rá: `=====`
