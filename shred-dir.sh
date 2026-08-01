#!/usr/bin/env bash
#
# shred-dir: рекурсивно shred'ит все файлы внутри указанного каталога,
# а затем удаляет все вложенные папки (rm -rf), оставляя сам каталог пустым.
#
# shred-dir: recursively shreds all files inside the specified directory,
# then removes all subdirectories (rm -rf), leaving the directory empty.
#
# Использование / Usage:
#   shred-dir [ФЛАГИ SHRED / SHRED FLAGS] [--lang ru|en] <каталог / directory>
#
# Все флаги, не являющиеся каталогом, пробрасываются в базовый shred.
# All non-directory flags are passed through to the base shred.
# Базовые флаги по умолчанию / Default base flags: -u -z -v -n 5
#
# Прогресс-бар выводится в терминал автоматически.
# Progress bar is shown in the terminal automatically.
#
# Язык определяется по переменной LANG или флагу --lang (ru|en).
# Language is detected from the LANG variable or the --lang flag (ru|en).
#
# Примеры / Examples:
#   shred-dir /home/downloads
#   shred-dir -n 3 /home/downloads
#   shred-dir -n 10 -s --lang en /home/downloads

set -euo pipefail

DEFAULT_PASSES=5
PROG_NAME="$(basename "$0")"

# Предварительная инициализация, чтобы не падать с set -u при формировании MSG
target=""
target_abs=""

# --- Определение языка / Language detection ---
LANG_CODE="ru"
case "${LANG:-}${LC_ALL:-}${LC_MESSAGES:-}" in
    en*|EN*|C|POSIX) LANG_CODE="en" ;;
    *) LANG_CODE="ru" ;;
esac

# Строки сообщений / Message strings.
declare -A MSG
set_lang() {
    case "$1" in
        en)
            MSG[usage]="Usage: $PROG_NAME [SHRED FLAGS] [--lang ru|en] <directory>"
            MSG[usage_body]="Recursively overwrites (shred) all files inside <directory>,
then removes all subdirectories, leaving the directory empty.

Default base flags: -u -z -v -n $DEFAULT_PASSES
  -u             remove file after overwriting
  -z             add a final overwrite with zeros
  -v             verbose output
  -n $DEFAULT_PASSES        number of overwrite passes

Any flag of the base shred can be added or overridden.
Progress bar is shown in the terminal.

Examples:
  $PROG_NAME /home/downloads
  $PROG_NAME -n 3 /home/downloads
  $PROG_NAME -n 10 -s --lang en /home/downloads"
            MSG[no_target]="Error: target directory not specified."
            MSG[bad_dir]="Error: directory '$target' does not exist or is inaccessible."
            MSG[not_dir]="Error: '$target_abs' is not a directory."
            MSG[found]="Files found:"
            MSG[no_files]="No files to overwrite."
            MSG[done_files]="Files overwritten and removed:"
            MSG[errors]="Errors:"
            MSG[shred_fail]="  ! shred failed:"
            MSG[done_dirs]="Directories removed:"
            MSG[finished]="Done. Directory '$target_abs' is now empty."
            MSG[target]="Target directory:"
            MSG[args]="shred args:"
            ;;
        ru|*)
            MSG[usage]="Использование: $PROG_NAME [ФЛАГИ SHRED] [--lang ru|en] <каталог>"
            MSG[usage_body]="Рекурсивно перезаписывает (shred) все файлы внутри <каталога>,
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
  $PROG_NAME -n 10 -s --lang en /home/downloads"
            MSG[no_target]="Ошибка: не указан целевой каталог."
            MSG[bad_dir]="Ошибка: каталог '$target' не существует или недоступен."
            MSG[not_dir]="Ошибка: '$target_abs' не является каталогом."
            MSG[found]="Найдено файлов:"
            MSG[no_files]="Файлов для перезаписи нет."
            MSG[done_files]="Перезаписано и удалено файлов:"
            MSG[errors]="Ошибок:"
            MSG[shred_fail]="  ! не удалось shred:"
            MSG[done_dirs]="Удалено папок:"
            MSG[finished]="Готово. Каталог '$target_abs' очищен."
            MSG[target]="Целевой каталог:"
            MSG[args]="Аргументы shred:"
            ;;
    esac
}
set_lang "$LANG_CODE"

usage() {
    cat <<EOF
${MSG[usage]}

${MSG[usage_body]}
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
        --lang)
            # значение берётся из следующего аргумента
            :
            ;;
        --lang=*)
            LANG_CODE="${arg#--lang=}"
            set_lang "$LANG_CODE"
            ;;
        --lang*)
            LANG_CODE="${arg#--lang}"
            set_lang "$LANG_CODE"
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

# Обработка --lang <значение> (отдельный аргумент).
new_shred_args=()
skip_next=false
for i in "${!shred_args[@]}"; do
    a="${shred_args[$i]}"
    if $skip_next; then
        skip_next=false
        continue
    fi
    if [[ "$a" == "--lang" ]]; then
        LANG_CODE="${shred_args[$((i+1))]:-}"
        set_lang "$LANG_CODE"
        skip_next=true
        continue
    fi
    new_shred_args+=("$a")
done
shred_args=("${new_shred_args[@]+"${new_shred_args[@]}"}")

if [[ -z "$target" ]]; then
    echo "${MSG[no_target]}" >&2
    usage
    exit 1
fi

if ! target_abs="$(cd "$target" 2>/dev/null && pwd)"; then
    echo "${MSG[bad_dir]}" >&2
    exit 1
fi

if [[ ! -d "$target_abs" ]]; then
    echo "${MSG[not_dir]}" >&2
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

echo ">> ${MSG[target]} $target_abs"
echo ">> ${MSG[args]} ${shred_args[*]}"
echo

# Подсчёт общего числа файлов для прогресс-бара.
total=0
while IFS= read -r -d '' _; do
    total=$((total + 1))
done < <(find "$target_abs" -mindepth 1 -type f -print0)

echo ">> ${MSG[found]} $total"
echo

if [[ "$total" -eq 0 ]]; then
    echo ">> ${MSG[no_files]}"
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
            echo "${MSG[shred_fail]} $f" >&2
        fi
    fi
done < <(find "$target_abs" -mindepth 1 -type f -print0)

# Завершаем строку прогресс-бара.
if [[ -t 1 ]] && [[ "$total" -gt 0 ]]; then
    printf '\n'
fi

echo
echo ">> ${MSG[done_files]} $cur"
if [[ $fail_count -gt 0 ]]; then
    echo ">> ${MSG[errors]} $fail_count" >&2
fi

# Финальный этап: удалить все вложенные папок.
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

echo ">> ${MSG[done_dirs]} $dir_count"
echo ">> ${MSG[finished]}"
