#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
    echo "Usage: $0 <executable.exe> [output-directory]"
    exit 1
fi

EXE="$(realpath "$1")"
OUT="${2:-${EXE%.*}_dist}"

if [[ ! -f "$EXE" ]]; then
    echo "Error: executable not found: $EXE" >&2
    exit 1
fi

if [[ -e "$OUT" ]]; then
    echo "Error: output directory already exists: $OUT" >&2
    exit 1
fi

mkdir -p "$OUT"

declare -A COPIED=()

# Windows system DLL directories (MSYS2 path format)
WINDOWS_SYSTEM_DIRS=(
    "/c/Windows/System32/"
    "/c/Windows/SysWOW64/"
    "/c/Windows/WinSxS/"
)

is_windows_system_dll() {
    local path
    path="$(cygpath -u "$1" 2>/dev/null || printf '%s' "$1")"
    path="${path,,}"

    for dir in "${WINDOWS_SYSTEM_DIRS[@]}"; do
        if [[ "$path" == "${dir,,}"* ]]; then
            return 0
        fi
    done

    return 1
}

copy_dll() {
    local dll="$1"
    local name

    [[ -f "$dll" ]] || return 0

    dll="$(realpath "$dll")"

    if is_windows_system_dll "$dll"; then
        return 0
    fi

    name="$(basename "$dll")"

    [[ -n "${COPIED[$name]+x}" ]] && return 0
    COPIED["$name"]=1

    echo "Copying: $name"
    cp -L "$dll" "$OUT/$name"

    resolve_dependencies "$dll"
}

resolve_dependencies() {
    local file="$1"
    local line dll

    while IFS= read -r line; do
        if [[ "$line" =~ \=\>\ ([^[:space:]]+) ]]; then
            dll="${BASH_REMATCH[1]}"
            [[ -f "$dll" ]] || continue
            copy_dll "$dll"
        fi
    done < <(ldd "$file" 2>/dev/null || true)
}

echo "Copying executable: $(basename "$EXE")"
cp "$EXE" "$OUT/"

resolve_dependencies "$EXE"

echo
echo "Distribution directory: $OUT"
echo "Done."

