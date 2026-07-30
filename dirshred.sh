#!/bin/bash
# dirshred — рекурсивный shred по папке.
# Все флаги передаются в базовый shred, но -n (кол-во проходов) по умолчанию = 5.

set -euo pipefail

usage() {
    cat <<EOF
Использование: dirshred [флаги shred] <путь_к_папке>

Рекурсивно вызывает shred для всех файлов в указанной папке
и её подпапках. Все флаги передаются в /usr/bin/shred,
но по умолчанию кол-во проходов (-n) равно 5.

Примеры:
  dirshred ~/downloads
  dirshred -n 10 -u ~/downloads
  dirshred -z -f ~/downloads
EOF
    exit "${1:-0}"
}

# Отделяем флаги shred от пути к папке.
shred_args=()
target=""

while (($#)); do
    case "$1" in
        -h|--help) usage 0 ;;
        --) shift; (($#)) && target="$1"; shift; break ;;
        -*) shred_args+=("$1"); shift ;;
        *)  if [[ -z "$target" ]]; then target="$1"; shift
            else shred_args+=("$target"); target="$1"; shift
            fi ;;
    esac
done

[[ -z "$target" ]] && usage 1

if [[ ! -d "$target" ]]; then
    echo "Ошибка: «$target» не является папкой." >&2
    exit 1
fi

# Если -n не задан явно — ставим 5 проходов по умолчанию.
has_n=0
for a in "${shred_args[@]:-}"; do
    case "$a" in -n*|--iterations*) has_n=1 ;; esac
done
(( has_n )) || shred_args+=("-n" "5")

# Разворачиваем путь в абсолютный.
target="$(cd "$target" && pwd)"

fail=0
while IFS= read -r -d '' f; do
    if shred "${shred_args[@]}" -- "$f"; then
        echo "shred: $f"
    else
        echo "ОШИБКА: $f" >&2
        fail=1
    fi
done < <(find "$target" -type f -print0)

exit "$fail"