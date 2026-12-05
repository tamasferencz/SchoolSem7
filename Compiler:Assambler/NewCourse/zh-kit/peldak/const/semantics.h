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
    bool is_const;      // UJ: true, ha const-kent deklaraltak
    bool assigned;      // UJ: kapott-e mar erteket (const ellenorzeshez)
    bool is_array;      // UJ: tomb-e
    int size;           // UJ: tomb merete (elemszam)
	var_data() : is_const(false), assigned(false), is_array(false), size(1) {}
    // UJ: az alapertelmezett parameterek miatt a regi var_data(sor, tipus, cimke) hivasok is mukodnek
	var_data(int i, type t, std::string l, bool c = false, bool arr = false, int s = 1)
	{
		decl_row = i;
		decl_type = t;
        label = l;
        is_const = c;
        assigned = false;
        is_array = arr;
        size = s;
	}
};

#endif
