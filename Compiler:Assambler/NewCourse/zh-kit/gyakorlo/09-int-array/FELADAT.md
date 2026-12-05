# 09. Integer tömb (órai feladat)
*(a lexer és a parser váza adott, az üres `{ }` blokkokat kell kitölteni)*

`integer array arr[100];`, `arr[i]`, `arr[i] := e;`, `read(arr[i]);`
- Szemantika: az index integer, `[]` előtt csak tömb.
- Kód: `.bss`-ben `resd 100`, elérés `[arr+4*ecx]`.

**Ezt gyakorlod:** a legnagyobb feladat: `var_data`, `.bss`, négy szabály.
Várt kimenet: `0` (bemenet: `5`).

## Lépések
- [ ] **Lexer** – `while.l` + `%token` / `%left` → `Cmd+Shift+B`: lefordul?
- [ ] **Parser** – új szabály helyőrzővel → lefordul, a `.ok` nem ad SYNTAX ERROR-t?
- [ ] **Szemantika** – a hibás tesztek a jó hibát adják?
- [ ] **Kód** – *ZH: osszes teszt*: minden PASS?

**Tipp:** CHEATSHEET-1 + 2: Tömb

**Megoldás** (csak a végén!): `peldak/int-array/while.y` – keress rá: `=====`
