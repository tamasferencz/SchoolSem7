# kozos: egy tesztfajlbol vagy mappabol megkeresi a feladat mappajat (ahol a Makefile van)
find_proj() {
    local p="$1"
    [ -f "$p" ] && p="$(dirname "$p")"
    p="$(cd "$p" && pwd)"
    while [ "$p" != "/" ] && [ ! -f "$p/Makefile" ]; do p="$(dirname "$p")"; done
    if [ ! -f "$p/Makefile" ]; then echo "Nem talalok Makefile-t: $1" >&2; exit 1; fi
    echo "$p"
}
