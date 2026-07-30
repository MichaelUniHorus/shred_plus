#!/usr/bin/env bash
#
# shred-dir: рекурсивно shred'ит все файлы внутри указанного каталога,
# а затем удаляет все вложенные папки (rm -rf), оставляя сам каталог пустым.
#
# Использование:
#   shred-dir [ФЛАГИ SHRED] <каталог>
#
# Все флаги, не являющиеся каталогом, пробрасываются в базовый shred.
# Базовые флаги по умолчанию: -u -z -v -n 5
#
# Прогресс-бар выводится в терминал автоматически.
#
# Примеры:
#   shred-dir /home/downloads
#   shred-dir -n 3 /home/downloads
#   shred-dir -n 10 -s /home/downloads

set -euo pipefail

DEFAULT_PASSES=5
PROG_NAME="$(basename "$0")"

usage() {
    cat <<EOF
Использование: $PROG_NAME [ФЛАГИ SHRED] <каталог>

Рекурсивно перезаписывает (shred) все файлы внутри <каталог>,
а затем удаляет все вложенные папки, оставляя сам каталог пустым.

Базовые флаги по умолчанию: -u -z -v -n $DEFAULT_PASSES
  -u             удалить файл после перезаписи
  -z             добить нулями в финальном проходе
  -v             подробный вывод
  -n $DEFAULT_PASSES        количество проходов перезаписи

Любой флаг базового shred можно добавить или переопределить.
Прогресс-бар выводится в терминал.

Примеры:
  $PROG_NAME /home/downloads
  $PROG_NAME -n 3 /home/downloads
  $PROG_NAME -n 10 -s /home/downloads
EOF
}

shred_args=()
target=""

for arg in "$@"; do
    case "$arg" in
        -h|--help)
            usage
            exit 0
            ;;
        -version)
            shred --version 2>&1 || true
            exit 0
            ;;
        -*)
            shred_args+=("$arg")
            ;;
        *)
            target="$arg"
            ;;
    esac
done

if [[ -z "$target" ]]; then
    echo "Ошибка: не указан целевой каталог." >&2
    usage
    exit 1
fi

if ! target_abs="$(cd "$target" 2>/dev/null && pwd)"; then
    echo "Ошибка: каталог '$target' не существует или недоступен." >&2
    exit 1
fi

if [[ ! -d "$target_abs" ]]; then
    echo "Ошибка: '$target_abs' не является каталогом." >&2
    exit 1
fi

# Базовые флаги по умолчанию.
have_u=false; have_z=false; have_v=false; have_n=false
for a in "${shred_args[@]+"${shred_args[@]}"}"; do
    case "$a" in
        -u|-u*) have_u=true ;;
        -z|-z*) have_z=true ;;
        -v|-v*) have_v=true ;;
        -n|-n*) have_n=true ;;
    esac
done

$have_u || shred_args+=("-u")
$have_z || shred_args+=("-z")
$have_v || shred_args+=("-v")
$have_n || shred_args+=("-n" "$DEFAULT_PASSES")
shred_args+=("-f")

# Защита от системных путей.
case "$target_abs" in
    /|/root|/home|/usr|/etc|/var|/bin|/sbin|/lib|/lib64|/boot|/dev|/proc|/sys|/run|/tmp|/opt)
        echo "Ошибка: отказ обрабатывать системный/опасный путь '$target_abs'." >&2
        exit 1
        ;;
esac

# --- Прогресс-бар ---
draw_bar() {
    local cur="$1" total="$2" file="$3"
    local width=40
    if [[ -t 1 ]]; then
        local pct=0 filled=0
        if [[ "$total" -gt 0 ]]; then
            pct=$(( cur * 100 / total ))
            filled=$(( cur * width / total ))
        fi
        local bar=""
        local i=0
        for ((i=0;i<width;i++)); do
            if [[ $i -lt $filled ]]; then bar+="#"
            else bar+="-"
            fi
        done
        local short="$file"
        if [[ ${#short} -gt 40 ]]; then
            short="...${short: -37}"
        fi
        printf '\r[%s] %3d%% (%d/%d) %s' "$bar" "$pct" "$cur" "$total" "$short"
    else
        printf '%d/%d %s\n' "$cur" "$total" "$file"
    fi
}

echo ">> Целевой каталог: $target_abs"
echo ">> Аргументы shred: ${shred_args[*]}"
echo

# Подсчёт общего числа файлов для прогресс-бара.
total=0
while IFS= read -r -d '' _; do
    total=$((total + 1))
done < <(find "$target_abs" -mindepth 1 -type f -print0)

echo ">> Найдено файлов: $total"
echo

if [[ "$total" -eq 0 ]]; then
    echo ">> Файлов для перезаписи нет."
fi

cur=0
fail_count=0

while IFS= read -r -d '' f; do
    if [[ -f "$f" ]]; then
        cur=$((cur + 1))
        draw_bar "$cur" "$total" "$f"
        if shred "${shred_args[@]}" -- "$f" >> /dev/null 2>&1; then
            :
        else
            fail_count=$((fail_count + 1))
            echo
            echo "  ! не удалось shred: $f" >&2
        fi
    fi
done < <(find "$target_abs" -mindepth 1 -type f -print0)

# Завершаем строку прогресс-бара.
if [[ -t 1 ]] && [[ "$total" -gt 0 ]]; then
    printf '\n'
fi

echo
echo ">> Перезаписано и удалено файлов: $cur"
if [[ $fail_count -gt 0 ]]; then
    echo ">> Ошибок: $fail_count" >&2
fi

# Финальный этап: удалить все вложенные папки.
IFS=$'\n' read -r -d '' -a sorted_dirs < <(
    find "$target_abs" -mindepth 1 -type d -print0 | sort -rz
) || true

dir_count=0
for d in "${sorted_dirs[@]+"${sorted_dirs[@]}"}"; do
    rm -rf -- "$d"
    dir_count=$((dir_count + 1))
done

# Добиваем прочие элементы (симлинки, сокеты и т.п.).
find "$target_abs" -mindepth 1 -exec rm -rf -- {} + 2>/dev/null || true

echo ">> Удалено папок: $dir_count"
echo ">> Готово. Каталог '$target_abs' очищен."