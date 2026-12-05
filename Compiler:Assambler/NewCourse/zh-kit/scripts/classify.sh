# Megj.: a generalt program exit kodja = ami a vegen az eax-ben maradt, ezert csak a >=128 (signal) szamit osszeomlasnak.
# kozos: tesztfajl nevebol a vart eredmeny, a fordito kimenetebol a kapott eredmeny
expected_of() {   # $1 = tesztfajl neve
    case "$(basename "$1" | tr 'A-Z' 'a-z')" in
        *lex*)                 echo "LEXICAL ERROR" ;;
        *synt*|*szint*)        echo "SYNTAX ERROR" ;;
        *seman*)               echo "SEMANTIC ERROR" ;;
        *.ok|*ok)              echo "OK" ;;
        *err*|*hiba*)          echo "ANY ERROR" ;;
        *)                     echo "OK" ;;
    esac
}
got_of() {        # $1 = exit kod, $2 = hibauzenet fajl
    if [ "$1" -eq 0 ]; then echo "OK"
    elif [ "$1" -ge 128 ]; then echo "CRASH"
    elif grep -qi "lexical error" "$2"; then echo "LEXICAL ERROR"
    elif grep -qi "syntax error" "$2"; then echo "SYNTAX ERROR"
    else echo "SEMANTIC ERROR"
    fi
}
G=$'\e[1;32m'; R=$'\e[1;31m'; Y=$'\e[1;33m'; B=$'\e[1m'; N=$'\e[0m'
