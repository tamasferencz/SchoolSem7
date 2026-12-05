# 07. Ciklus: `for i := e1 to e2 do ... done`
*(mind a négy réteg a te dolgod, mint a ZH-n)*

- Szemantika: `i` deklarált és integer; `e1`, `e2` integer.
- Kód: i := e1; amíg i <= e2: mag; i := i + 1.

**Ezt gyakorlod:** új nemterminális (`%type <code>`), sok `$N`, változó a ciklusban.
Várt kimenet: `1 4 9 16 25`.

## Lépések
- [ ] **Lexer** – `while.l` + `%token` / `%left` → `Cmd+Shift+B`: lefordul?
- [ ] **Parser** – új szabály helyőrzővel → lefordul, a `.ok` nem ad SYNTAX ERROR-t?
- [ ] **Szemantika** – a hibás tesztek a jó hibát adják?
- [ ] **Kód** – *ZH: osszes teszt*: minden PASS?

**Tipp:** CHEATSHEET-1: Új nemterminális; CHEATSHEET-2: For

**Megoldás** (csak a végén!): `peldak/for/while.y` – keress rá: `=====`
