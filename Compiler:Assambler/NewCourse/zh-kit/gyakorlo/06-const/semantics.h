#ifndef SEMANTICS_H
#define SEMANTICS_H

#include<iostream>
#include<string>
#include<map>
#include<sstream>

enum type { integer, boolean };

struct expression_descriptor {
    type expr_type;
    std::string expr_code;
    expression_descriptor(type t, std::string s) {
        expr_type = t;
        expr_code = s;
    }
};

struct var_data {
    int decl_row;
    type decl_type;
    std::string label;
    bool is_const;          // ÚJ: const-e?
    bool assigned;          // ÚJ: kapott-e már értéket?

    var_data() : is_const(false), assigned(false) {}

    var_data(int i, type t, std::string l, bool c = false) {
        decl_row = i;
        decl_type = t;
        label = l;
        is_const = c;       // ÚJ: a 4. paraméterből
        assigned = false;   // ÚJ: kezdetben még nem kapott értéket
    }
};

#endif
