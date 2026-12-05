# Minták – kész akcióblokkok forma szerint

Keresd meg, melyik formára hasonlít a feladatod, másold be, és cseréld ki a **NAGYBETŰS** részeket.
Szemantika: **név** (`T_ID`) → szimbólumtábla (`*$N`); **kifejezés** (`expression`) → `$N->expr_type`.

| Forma | Példák | Minta |
| --- | --- | --- |
| kifejezés, 1 gyerek, sima | `-x`, `not x`, `x*2`, `int(r)` | [A](#a) |
| kifejezés, 1 gyerek, ugrásos | `abs(x)` | [B](#b) |
| kifejezés, 2 gyerek, sima (integer) | `+ - * div mod` | [C](#c) |
| kifejezés, 2 gyerek, összehasonlítás (boolean) | `= != < <= > >=` | [D](#d) |
| kifejezés, 2 gyerek, ugrásos | `min`, `max` | [E](#e) |
| kifejezés, 3 gyerek | `x in [a .. b]`, `(c ? a : b)` | [F](#f) |
| kifejezés, ciklusos | `x >> y` | [G](#g) |
| utasítás, csak név | `inc a;`, `dec a;` | [H](#h) |
| utasítás, név + kifejezés | `a += 5;` | [I](#i) |
| utasítás, feltétel + utasítások | `if`, `unless` | [J](#j) |
| ciklus: elöl tesztel | `while` | [K](#k) |
| ciklus: hátul tesztel | `repeat … until` | [L](#l) |
| ciklus: számlálós | `for i := a to b` | [M](#m) |
| ciklus: n-szer | `duplicate`, `times 3 do … done` | [N](#n) |

Közös darabok (a mintákban `TYPE_ERROR` / `UNDECLARED` helyén):
```cpp
// TYPE_ERROR
        {
           std::stringstream ss;
           ss << get_line_number() << ": Type error." << std::endl;
           error( ss.str().c_str() );
        }
// UNDECLARED (név: $N)
        if( symbol_table.count(*$N) == 0 )
        {
            std::stringstream ss;
            ss << "Undeclared variable: " << *$N << std::endl;
            error( ss.str().c_str() );
        }
```

---

## Kifejezések (`expression` ág, `$$ = new expression_descriptor(...)`)

### A
**1 gyerek, sima** – pl. `T_NEG expression` (`-x`), `$2` a gyerek
```cpp
        if( $2->expr_type != integer )   TYPE_ERROR
        $$ = new expression_descriptor(integer, std::string("") +
                $2->expr_code +              // eax = x
                "neg eax\n");                // ← UTASÍTÁS: neg eax / shl eax, 1 / xor al, 1 (not, boolean!)
        delete $2;
```

### B
**1 gyerek, ugrásos** – `abs(x)`: `T_ABS T_OPEN expression T_CLOSE`, `$3` a gyerek
```cpp
        if( $3->expr_type != integer )   TYPE_ERROR
        std::string vege = new_label();
        $$ = new expression_descriptor(integer, std::string("") +
                $3->expr_code +              // eax = x
                "cmp eax, 0\n" +
                "jge near " + vege + "\n" +  // ha x >= 0: kész
                "neg eax\n" +                // különben eax = -x
                vege + ":\n");
        delete $3;
```

### C
**2 gyerek, sima** – `expression T_OP expression`, `$1` bal, `$3` jobb
```cpp
        if( $1->expr_type != integer || $3->expr_type != integer )   TYPE_ERROR
        $$ = new expression_descriptor(integer, std::string("") +
                $3->expr_code + "push eax\n" +   // jobb → verem
                $1->expr_code + "pop ebx\n" +    // eax = bal, ebx = jobb
                "add eax, ebx\n");               // ← UTASÍTÁS (MUVELETEK.md): sub / mul ebx / div ebx (+ elején xor edx, edx)
        delete $1;
        delete $3;
```

### D
**2 gyerek, összehasonlítás** – eredmény **boolean**
```cpp
        if( $1->expr_type != integer || $3->expr_type != integer )   TYPE_ERROR
        $$ = new expression_descriptor(boolean, std::string("") +
                $3->expr_code + "push eax\n" +
                $1->expr_code + "pop ebx\n" +
                "cmp eax, ebx\n" +
                "setle al\n");                   // ← sete / setne / setl / setle / setg / setge
        delete $1;
        delete $3;
```

### E
**2 gyerek, ugrásos** – `min(a, b)`: `T_MIN T_OPEN expression T_COMMA expression T_CLOSE`, `$3` = a, `$5` = b
```cpp
        if( $3->expr_type != integer || $5->expr_type != integer )   TYPE_ERROR
        std::string vege = new_label();
        $$ = new expression_descriptor(integer, std::string("") +
                $5->expr_code + "push eax\n" +
                $3->expr_code + "pop ebx\n" +    // eax = a, ebx = b
                "cmp eax, ebx\n" +
                "jle near " + vege + "\n" +      // ← min: jle, max: jge (ha jó az a, ugorj)
                "mov eax, ebx\n" +               // különben b
                vege + ":\n");
        delete $3;
        delete $5;
```

### F
**3 gyerek** – `x in [a .. b]`: `expression T_IN T_SOPEN expression T_DOTDOT expression T_SCLOSE`, `$1` = x, `$4` = a, `$6` = b
```cpp
        if( $1->expr_type != integer || $4->expr_type != integer || $6->expr_type != integer )   TYPE_ERROR
        $$ = new expression_descriptor(boolean, std::string("") +
                $6->expr_code + "push eax\n" +   // b → verem
                $4->expr_code + "push eax\n" +   // a → verem
                $1->expr_code +                  // eax = x
                "pop ebx\n" +                    // ebx = a  (fordított sorrendben jönnek ki!)
                "pop ecx\n" +                    // ecx = b
                "cmp eax, ebx\n" + "setge bl\n" +    // bl = (x >= a)
                "cmp eax, ecx\n" + "setle al\n" +    // al = (x <= b)
                "and al, bl\n");                     // al = mindkettő
        delete $1; delete $4; delete $6;
```
**Ternáris** `(c ? a : b)`: `T_OPEN expression T_QUESTION expression T_COLON expression T_CLOSE`, `$2` = c, `$4` = a, `$6` = b
```cpp
        if( $2->expr_type != boolean || $4->expr_type != $6->expr_type )   TYPE_ERROR
        std::string kulonben = new_label();
        std::string vege = new_label();
        $$ = new expression_descriptor($4->expr_type, std::string("") +
                $2->expr_code + "cmp al, 1\n" +
                "jne near " + kulonben + "\n" +  // c hamis → b ág
                $4->expr_code +
                "jmp " + vege + "\n" +
                kulonben + ":\n" +
                $6->expr_code +
                vege + ":\n");
        delete $2; delete $4; delete $6;
```

### G
**Ciklusos kifejezés** – `x >> y`, `$1` = x, `$3` = y
```cpp
        if( $1->expr_type != integer || $3->expr_type != integer )   TYPE_ERROR
        std::string eleje = new_label();
        std::string vege = new_label();
        $$ = new expression_descriptor(integer, std::string("") +
                $3->expr_code + "push eax\n" +
                $1->expr_code + "pop ecx\n" +    // eax = x, ecx = y (számláló)
                eleje + ":\n" +
                "cmp ecx, 0\n" +
                "je near " + vege + "\n" +
                "xor edx, edx\n" + "mov ebx, 2\n" + "div ebx\n" +   // ← MAG: eax /= 2
                "dec ecx\n" +
                "jmp " + eleje + "\n" +
                vege + ":\n");
        delete $1;
        delete $3;
```

---

## Utasítások (`statement` / `assignment` / `loop` ág, `$$ = new std::string(...)`)

### H
**Csak név** – `inc a;`: `T_INC T_ID T_SEMICOLON`, `$2` = név
```cpp
        UNDECLARED ($2)
        if( symbol_table[*$2].decl_type != integer )   TYPE_ERROR
        $$ = new std::string(std::string("") +
                "inc dword [" + symbol_table[*$2].label + "]\n");   // ← inc / dec
        delete $2;
```

### I
**Név + kifejezés** – `a += e;`: `T_ID T_ADDASSIGN expression T_SEMICOLON`, `$1` = név, `$3` = e
```cpp
        UNDECLARED ($1)
        if( symbol_table[*$1].decl_type != integer || $3->expr_type != integer )   TYPE_ERROR
        $$ = new std::string(std::string("") +
                $3->expr_code +                                      // eax = e
                "add [" + symbol_table[*$1].label + "], eax\n");     // a += eax   (← sub)
        delete $1;
        delete $3;
```

### J
**Feltétel + utasítások** – `unless c then s endunless` (= ha HAMIS, fusson): `$2` = c, `$4` = s
```cpp
        if( $2->expr_type != boolean )   TYPE_ERROR
        std::string vege = new_label();
        $$ = new std::string(std::string("") +
                $2->expr_code + "cmp al, 1\n" +
                "je near " + vege + "\n" +       // ← if: jne (hamisnál ugrik át), unless: je
                *$4 +
                vege + ":\n");
        delete $2;
        delete $4;
```

### K
**Elöl tesztelő ciklus** – `while c do s done` (a kiinduló kódban így van), `$2` = c, `$4` = s
```cpp
        if( $2->expr_type != boolean )   TYPE_ERROR
        std::string eleje = new_label();
        std::string vege = new_label();
        $$ = new std::string(std::string("") +
                eleje + ":\n" +
                $2->expr_code + "cmp al, 1\n" +
                "jne near " + vege + "\n" +      // hamis → kilép
                *$4 +
                "jmp " + eleje + "\n" +
                vege + ":\n");
        delete $2;
        delete $4;
```

### L
**Hátul tesztelő ciklus** – `repeat s until c;`, `$2` = s, `$4` = c
```cpp
        if( $4->expr_type != boolean )   TYPE_ERROR
        std::string eleje = new_label();
        $$ = new std::string(std::string("") +
                eleje + ":\n" +
                *$2 +
                $4->expr_code + "cmp al, 1\n" +
                "jne near " + eleje + "\n");     // amíg hamis, vissza
        delete $2;
        delete $4;
```

### M
**Számlálós ciklus** – `for i := e1 to e2 do s done`, `$2` = i, `$4` = e1, `$6` = e2, `$8` = s
```cpp
        UNDECLARED ($2)
        if( symbol_table[*$2].decl_type != integer || $4->expr_type != integer || $6->expr_type != integer )   TYPE_ERROR
        std::string i = symbol_table[*$2].label;
        std::string eleje = new_label();
        std::string vege = new_label();
        $$ = new std::string(std::string("") +
                $4->expr_code + "mov [" + i + "], eax\n" +           // i := e1
                eleje + ":\n" +
                $6->expr_code + "cmp dword [" + i + "], eax\n" +     // i > e2 ?
                "jg near " + vege + "\n" +
                *$8 +
                "inc dword [" + i + "]\n" +                          // i := i + 1
                "jmp " + eleje + "\n" +
                vege + ":\n");
        delete $2; delete $4; delete $6; delete $8;
```

### N
**N-szer ismétlés** – `times e do s done`, `$2` = e (hányszor), `$4` = s.  (`duplicate s`: `"mov ecx, 2\n"` az első két sor helyett, `*$2` a mag)
```cpp
        if( $2->expr_type != integer )   TYPE_ERROR
        std::string eleje = new_label();
        std::string vege = new_label();
        $$ = new std::string(std::string("") +
                $2->expr_code + "mov ecx, eax\n" +   // ecx = hányszor
                eleje + ":\n" +
                "cmp ecx, 0\n" +
                "je near " + vege + "\n" +
                "push ecx\n" +                       // a mag (write = call) elrontaná az ecx-et
                *$4 +
                "pop ecx\n" +
                "dec ecx\n" +
                "jmp " + eleje + "\n" +
                vege + ":\n");
        delete $2;
        delete $4;
```
