# 01. Új bináris operátor: `<=`
*(mind a négy réteg a te dolgod, mint a ZH-n)*

`a <= b` – igaz, ha a kisebb vagy egyenlő, mint b.
- Szemantika: mindkét oldal integer, az eredmény **boolean**.
- Precedencia: ugyanaz, mint a `<`-é.

**Ezt gyakorlod:** a teljes 4 réteg a legegyszerűbb esetben. A GYORSTALPALO.md ezt lépésről lépésre végigviszi.
Várt kimenet: `true false true`.

## Lépések
- [ ] **Lexer** – `while.l` + `%token` / `%left` → `Cmd+Shift+B`: lefordul?
- [ ] **Parser** – új szabály helyőrzővel → lefordul, a `.ok` nem ad SYNTAX ERROR-t?
- [ ] **Szemantika** – a hibás tesztek a jó hibát adják?
- [ ] **Kód** – *ZH: osszes teszt*: minden PASS?

**Tipp:** CHEATSHEET-2: Bináris művelet (setle)

**Megoldás** (csak a végén!): `peldak/less-equal/while.y` – keress rá: `=====`
