# batpak

Packer for banix: puts exe, com, js, vbs, ps1 and any other files into one self-extracting batch file that keeps them in a cache and runs its entry.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | dev |
| bin | `batpak` |
| depends | [argp][] |
| license | MIT |

```bat
batpak pack tool.bat tool.exe -t 1.0 -e
batpak add tool.bat docs -r -p docs
tool.bat --flag value
```

A pack is a stub, an index and data blocks. Run, it unpacks every entry of its default tag into `%LOCALAPPDATA%\batpak\<name>\<tag>` (or wherever `dest` says), skips files already there, checks sha256, and runs the entry with its arguments, returning its exit code. Packing and unpacking need neither PowerShell nor Windows Script Host: only `certutil`, `makecab`, `expand` and `findstr`.

Entries are stored as text, base64 or LZX cab, one block per distinct content. One pack holds several tags (versions) of its entries. `batpak` lists, extracts, renames, retags, updates and removes entries and tags in place, and builds or updates a pack from a `batpak.ini` manifest for CI.

```bat
batpak ls tool.bat -l
batpak tag tool.bat add 1.1 --from 1.0
batpak update tool.bat tool.exe@1.1 build\tool.exe
batpak tag tool.bat default 1.1
batpak apply tool.bat batpak.ini
```

The full command line, file format and manifest are in [SPEC.md](SPEC.md).

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install batpak
```

## Status

Works. Every command of SPEC.md is implemented except those its section 12 lists; tests run against the modular and the built command. The command also comes as one `.bat` file in the release.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
