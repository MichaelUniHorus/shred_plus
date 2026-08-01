# shred_plus

Рекурсивный shred для каталогов в Linux.
Recursive shred for directories on Linux.

## Назначение / Purpose

`shred-dir.sh` перезаписывает все файлы внутри указанного каталога и его
подкаталогов с помощью утилиты `shred`, а затем удаляет все вложенные папки,
оставляя сам каталог пустым.

`shred-dir.sh` overwrites all files inside the specified directory and its
subdirectories using the `shred` utility, then removes all subdirectories,
leaving the directory itself empty.

Скрипт пробрасывает флаги базового `shred` и задаёт значения по умолчанию:
5 проходов перезаписи, добивание нулями, удаление файлов после обработки и
подробный вывод.

The script passes flags through to the base `shred` and sets default values:
5 overwrite passes, a final pass with zeros, file removal after processing,
and verbose output.

## Требования / Requirements

- Linux
- GNU `shred` (часть coreutils / part of coreutils)
- `bash`
- `curl` (для автообновления / for self-update)

## Установка / Installation

```sh
chmod +x shred-dir.sh
sudo mv shred-dir.sh /usr/local/bin/shred-dir
```

## Использование / Usage

```sh
shred-dir [ФЛАГИ SHRED / SHRED FLAGS] [--lang ru|en] [--no-update] <каталог / directory>
```

### Автообновление / Self-update

При каждом запуске скрипт сверяет свою версию с последним релизом на GitHub
и при необходимости скачивает новую версию, заменяя сам себя, после чего
перезапускается. Для работы автообновления требуется `curl` и доступ к сети.
Флаг `--no-update` отключает проверку.

On every launch the script compares its version with the latest GitHub
release and, if needed, downloads the new version, replaces itself, and
restarts. Requires `curl` and network access. Use `--no-update` to skip.

```sh
shred-dir --no-update /home/user/downloads
```

### Язык / Language

Язык вывода определяется по переменной окружения `LANG` или флагом `--lang`.
По умолчанию — русский (`ru`). Доступные значения: `ru`, `en`.

Output language is detected from the `LANG` environment variable or the
`--lang` flag. Defaults to Russian (`ru`). Available values: `ru`, `en`.

```sh
shred-dir --lang en /home/user/downloads
LANG=en_US.UTF-8 shred-dir /home/user/downloads
```

### Базовые флаги по умолчанию / Default base flags

| Флаг / Flag | Назначение / Purpose                                       |
|-------------|-----------------------------------------------------------|
| `-u`        | удалить файл после перезаписи / remove file after overwriting |
| `-z`        | добить нулями в финальном проходе / final pass with zeros     |
| `-v`        | подробный вывод / verbose output                             |
| `-n 5`      | количество проходов перезаписи / number of overwrite passes  |

Любой из этих флагов можно переопределить или дополнить другими флагами `shred`.
Any of these flags can be overridden or extended with other `shred` flags.

### Примеры / Examples

```sh
shred-dir /home/user/downloads
shred-dir -n 3 /home/user/downloads
shred-dir -n 10 -s --lang en /home/user/downloads
```

## Особенности / Features

- Рекурсивный обход всех файлов через `find`.
  Recursive traversal of all files via `find`.
- Прогресс-бар в терминале с отображением процента и числа обработанных файлов.
  Terminal progress bar showing percentage and processed file count.
- Финальный этап `rm -rf` для всех вложенных каталогов после перезаписи.
  Final `rm -rf` step for all subdirectories after overwriting.
- Двуязычный вывод (русский / английский).
  Bilingual output (Russian / English).
- Автообновление с GitHub при каждом запуске.
  Self-update from GitHub on every launch.
- Целевой каталог остаётся пустым.
  Target directory remains empty.

## Предупреждение / Warning

Перезапись необратима. Восстановить удалённые таким образом данные нельзя.
Скрипт не имеет защиты от обработки системных каталогов. Перед запуском
убедитесь, что указан правильный путь.

Overwriting is irreversible. Data removed this way cannot be recovered.
The script has no protection against processing system directories. Before
running, make sure the specified path is correct.