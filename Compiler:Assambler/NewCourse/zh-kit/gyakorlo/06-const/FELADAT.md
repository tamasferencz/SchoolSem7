# 06. Const változók (órai feladat, lexer + parser adott)
*(a lexer és a parser váza adott, az üres `{ }` blokkokat kell kitölteni)*

`const integer a;` – csak egyszer kaphat értéket (értékadás vagy read).
- A const nem új típus. Tipp: `var_data` bővítése a `semantics.h`-ban.

**Ezt gyakorlod:** a szimbólumtábla bővítése, csak szemantika (nincs új kód).
Várt kimenet: `12 12 true`.

## Lépések
- [ ] **Lexer** – `while.l` + `%token` / `%left` → `Cmd+Shift+B`: lefordul?
- [ ] **Parser** – új szabály helyőrzővel → lefordul, a `.ok` nem ad SYNTAX ERROR-t?
- [ ] **Szemantika** – a hibás tesztek a jó hibát adják?
- [ ] **Kód** – *ZH: osszes teszt*: minden PASS?

**Tipp:** CHEATSHEET-1: Új tulajdonság a változón, Const csak egyszer

**Megoldás** (csak a végén!): `peldak/const/while.y` – keress rá: `=====`
