# 11. Módosító: `duplicate utasítás`
*(mind a négy réteg a te dolgod, mint a ZH-n)*

Az utasítást kétszer hajtja végre. Önmagában nem utasítás.

**Ezt gyakorlod:** rekurzív `statement` szabály, és miért nem szabad a kódot kétszer bemásolni (dupla címkék).
Várt kimenet: `1 1 4 0 0 0 0`.

## Lépések
- [ ] **Lexer** – `while.l` + `%token` / `%left` → `Cmd+Shift+B`: lefordul?
- [ ] **Parser** – új szabály helyőrzővel → lefordul, a `.ok` nem ad SYNTAX ERROR-t?
- [ ] **Szemantika** – a hibás tesztek a jó hibát adják?
- [ ] **Kód** – *ZH: osszes teszt*: minden PASS?

**Tipp:** CHEATSHEET-2: Duplicate

**Megoldás** (csak a végén!): `peldak/duplicate/while.y` – keress rá: `=====`
