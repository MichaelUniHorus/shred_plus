#!/usr/bin/env bash
# branch-name.sh: генерирует следующий номер ветки
# Usage: ./branch-name.sh bugfix [description]
#
# Примеры:
#   ./branch-name.sh bugfix          → bugfix-003
#   ./branch-name.sh feature login   → feature-007-login
#   ./branch-name.sh docs --desc     → docs-012-api-reference

set -euo pipefail

PREFIX="${1:-}"
DESCRIPTION="${2:-}"

if [[ -z "$PREFIX" ]]; then
    echo "Usage: $0 <prefix> [description]" >&2
    echo "Prefixes: bugfix | feature | docs | alarm-asap" >&2
    exit 1
fi

# Убираем / из префикса если пользователь случайно ввёл /bugfix
PREFIX="${PREFIX#/}"

# Считаем существующие ветки с этим префиксом в remote + local
NEXT=1
while read -r branch; do
    # Извлекаем номер из вида prefix-123-...
    num="$(echo "$branch" | grep -oE "^$PREFIX-[0-9]+" | grep -oE '[0-9]+' || true)"
    if [[ -n "$num" && "$num" =~ ^[0-9]+$ ]]; then
        if [[ "$num" -ge "$NEXT" ]]; then
            NEXT=$((num + 1))
        fi
    fi
done < <(git branch -a 2>/dev/null | sed 's/^[* ]*//' | grep -E "^$PREFIX-[0-9]+" || true)

# Форматируем номер в три цифры
FORMATTED="$(printf '%03d' $NEXT)"

if [[ -n "$DESCRIPTION" && "$DESCRIPTION" != "--desc" ]]; then
    echo "${PREFIX}-${FORMATTED}-${DESCRIPTION}"
else
    echo "${PREFIX}-${FORMATTED}"
fi