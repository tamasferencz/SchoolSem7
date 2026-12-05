# 10. Ternáris: `(c ? a : b)`
*(mind a négy réteg a te dolgod, mint a ZH-n)*

Mindig zárójelben. Az eredmény a, ha c igaz, különben b.
- Szemantika: c boolean; a és b típusa egyezik.

**Ezt gyakorlod:** if-else kifejezésként, két ág címkékkel.
Várt kimenet: `1 false 10`.

## Lépések
- [ ] **Lexer** – `while.l` + `%token` / `%left` → `Cmd+Shift+B`: lefordul?
- [ ] **Parser** – új szabály helyőrzővel → lefordul, a `.ok` nem ad SYNTAX ERROR-t?
- [ ] **Szemantika** – a hibás tesztek a jó hibát adják?
- [ ] **Kód** – *ZH: osszes teszt*: minden PASS?

**Tipp:** CHEATSHEET-2: Ternáris

**Megoldás** (csak a végén!): `peldak/ternary/while.y` – keress rá: `=====`
