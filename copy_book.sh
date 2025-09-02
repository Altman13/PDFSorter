#!/usr/bin/env bash
set -euo pipefail

SRC="$HOME/Собранные_книги/pdf"
DST="$SRC"

CATEGORIES=("Программирование" "Девопс" "Сети" "Безопасность" "Базы данных" "Прочее")

for cat in "${CATEGORIES[@]}"; do
    mkdir -p "$DST/$cat"
done

categorize_book() {
    local fname_lower
    fname_lower=$(echo "$1" | tr '[:upper:]' '[:lower:]')

    if [[ "$fname_lower" =~ python|java|go|c_|javascript|php ]]; then
        echo "Программирование"
    elif [[ "$fname_lower" =~ devops|docker|kubernetes|ansible|ci|cd ]]; then
        echo "Девопс"
    elif [[ "$fname_lower" =~ network|tcp|udp|firewall|dns ]]; then
        echo "Сети"
    elif [[ "$fname_lower" =~ security|pentest|hacker|kali ]]; then
        echo "Безопасность"
    elif [[ "$fname_lower" =~ sql|database|postgres|mysql|mongodb ]]; then
        echo "Базы данных"
    else
        echo "Прочее"
    fi
}

copy_safe() {
    local src_file="$1"
    local dest_dir="$2"
    mkdir -p "$dest_dir"
    local base_name=$(basename "$src_file")
    local dest_file="$dest_dir/$base_name"
    local i=1

    while [ -e "$dest_file" ]; do
        dest_file="$dest_dir/${base_name%.*}_копия$i.${base_name##*.}"
        i=$((i+1))
    done

    echo "Копируем: '$src_file' → '$dest_file'"
    cp "$src_file" "$dest_file"
}

# Формируем исключения для find (чтобы не заходить в папки категорий)
EXCLUDES=()
for cat in "${CATEGORIES[@]}"; do
    EXCLUDES+=(-not -path "$DST/$cat/*")
done

# Рекурсивный поиск PDF, исключая папки категорий
find "$SRC" -type f -iname "*.pdf" "${EXCLUDES[@]}" -print0 |
while IFS= read -r -d '' file; do
    category=$(categorize_book "$(basename "$file")")
    copy_safe "$file" "$DST/$category"
done

echo "Сортировка завершена!"
