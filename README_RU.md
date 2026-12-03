# batpak

Упаковщик banix: кладёт exe, com, js, vbs, ps1 и любые другие файлы в один самораспаковывающийся batch-файл, который держит их в кэше и запускает точку входа.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.2 |
| category | dev |
| bin | `batpak` |
| depends | [argp][] |
| license | MIT |

```bat
batpak pack tool.bat tool.exe -t 1.0 -e
batpak add tool.bat docs -r -p docs
tool.bat --flag value
```

Пакет — это заглушка, индекс и блоки данных. При запуске он распаковывает все записи тега по умолчанию в `%LOCALAPPDATA%\batpak\<name>\<tag>` (или туда, куда указывает `dest`), пропускает файлы, которые уже на месте, проверяет sha256 и запускает точку входа с аргументами, возвращая её код выхода. Упаковке и распаковке не нужны ни PowerShell, ни Windows Script Host: только `certutil`, `makecab`, `expand` и `findstr`.

Записи хранятся текстом, в base64 или в cab (LZX), по одному блоку на каждое различное содержимое. Один пакет держит несколько тегов (версий) записей. `batpak` показывает, извлекает, переименовывает, переносит между тегами, обновляет и удаляет записи и теги на месте, а для CI собирает или обновляет пакет по манифесту `batpak.ini`.

```bat
batpak ls tool.bat -l
batpak tag tool.bat add 1.1 --from 1.0
batpak update tool.bat tool.exe@1.1 build\tool.exe
batpak tag tool.bat default 1.1
batpak apply tool.bat batpak.ini
```

Полная командная строка, формат файла и манифест — в [SPEC.md](SPEC.md) (на английском).

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install batpak
```

## Состояние

Работает. Реализованы все команды SPEC.md, кроме перечисленных в её разделе 12; тесты гоняются на модульной и на собранной команде. Команда есть и одним файлом `.bat` в релизе.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
