#!/usr/bin/env bash
set -euo pipefail

BASE="$HOME/Собранные_книги/pdf"

# Сохраняем уже встреченные хэши
declare -A seen_hashes

# Рекурсивно обходим все PDF
find "$BASE" -type f -iname "*.pdf" -print0 | while IFS= read -r -d '' file; do
    # Вычисляем md5
    hash=$(md5 -q "$file")

    if [[ -n "${seen_hashes[$hash]:-}" ]]; then
        echo "Дубликат найден, удаляем: $file"
        rm "$file"
    else
        seen_hashes[$hash]=1
    fi
done

echo "Удаление дубликатов завершено!"
