# 08. Alapértelmezett érték: `integer a = 12;` (órai feladat)
*(a lexer és a parser váza adott, az üres `{ }` blokkokat kell kitölteni)*

- Szemantika: a változó és a kifejezés típusa egyezik.
- Kód: a `main:` után beállítja az értékeket. Tipp: a deklarációk is kapjanak kódot (`%type <code>`).

**Ezt gyakorlod:** a `program` szabály módosítása, kód a deklarációkból.
Várt kimenet: `14 28`.

## Lépések
- [ ] **Lexer** – `while.l` + `%token` / `%left` → `Cmd+Shift+B`: lefordul?
- [ ] **Parser** – új szabály helyőrzővel → lefordul, a `.ok` nem ad SYNTAX ERROR-t?
- [ ] **Szemantika** – a hibás tesztek a jó hibát adják?
- [ ] **Kód** – *ZH: osszes teszt*: minden PASS?

**Tipp:** CHEATSHEET-2: Ha a program szabályt is módosítani kell

**Megoldás** (csak a végén!): `peldak/default_value/while.y` – keress rá: `=====`
