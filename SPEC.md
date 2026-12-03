# batpak — specification

Status: version 0.1.0 implements everything below except what section 12 lists as not done.

`batpak` builds and edits **packs**: self-extracting batch files that carry `exe`, `com`, `js` (JScript), `vbs`, `ps1` and any other files, keep them in a cache and run them. Packing and unpacking need neither PowerShell nor Windows Script Host: only `cmd.exe`, `certutil.exe`, `makecab.exe`, `expand.exe`, `findstr.exe`.

The payload itself may still need a host to run: `vbs` and `js` need `cscript`, `ps1` needs PowerShell.

## 1. Terms

| term | meaning |
|---|---|
| pack | the built `.bat` file: a stub, an index and data blocks |
| stub | the batch code at the top of a pack that checks the cache, unpacks and runs |
| entry | one file in a pack: a logical path and a tag, plus properties |
| tag | a version of entries; a pack holds one or more tags |
| default tag | the tag the stub runs |
| block | stored file content; entries refer to blocks, equal blocks are kept once |

### 1.1 Entry address

```
PATH[@TAG]
```

- `PATH` is the logical path inside the pack with `/` separators, such as `bin/ash.vbs`. `*` and `?` match as in `cmd` wildcards; matching ignores case.
- `@TAG` omitted means the default tag (or every tag for `ls -a`). This is a shorthand only: every entry is stored with an explicit tag.

### 1.2 Names

Pack names and tags hold only letters, digits and `. _ + -`.

### 1.3 Tags

- Every entry has a tag. There are no untagged entries and no entries shared between tags.
- Content shared between tags is several entries referring to one block, so it costs index lines only.
- `add` with a tag the pack does not have yet creates it. The first tag a pack gets becomes its default tag.

## 2. Command line

The pack is always the first operand after the command.

```
Usage: batpak [-y] [-q] COMMAND PACK [ARG]...

  new     PACK [-n NAME] [-t TAG] [-f]        empty pack: stub and index only
  add     PACK SRC... [ENTRY-OPTION]...       add files; a folder with -r
  pack    PACK SRC... [ENTRY-OPTION]... [-f]  new + add
  update  PACK ENTRY [SRC] [-S]               new content for an entry
  set     PACK ENTRY... ENTRY-OPTION...       change entry properties
  mv      PACK ENTRY NEWPATH[@TAG]            rename or retag an entry
  rm      PACK ENTRY...                       remove entries
  x       PACK [ENTRY...] [-d DIR] [-o]       extract; --to-dest as the pack would
  cat     PACK ENTRY                          one entry to stdout
  ls      PACK [ENTRY...] [-l] [-a]           list entries
  show    PACK [ENTRY]                        pack header, or one entry in full
  verify  PACK                                check every block against its sha256
  tag     PACK [add NEW [--from OLD] | mv OLD NEW | rm TAG | default TAG]
  ini     PACK [-o FILE]                      print the index as batpak.ini
  apply   PACK FILE.ini                       build or update PACK from batpak.ini

  -y, --yes       answer yes to every question
  -q, --quiet     print only errors
  -h, --help      display this help and exit
      --version   output version information and exit
```

Options may stand anywhere after `batpak`. `cmd` splits unquoted arguments at `=`, so no option takes the form `KEY=VALUE`.

### 2.1 Commands

**`new PACK [-n NAME] [-t TAG] [-f]`** writes a pack with a stub and an empty index. `NAME` defaults to the file name of `PACK` without extension. `-t` sets the default tag. An existing `PACK` is a conflict (exit 4) unless `-f`.

**`add PACK SRC... [ENTRY-OPTION]...`** adds one entry per file. A folder needs `-r`; its files get paths relative to the folder, under `-p`. An entry that already exists at the same `PATH@TAG` is a conflict unless `-y`, which replaces it.

**`pack PACK SRC... [ENTRY-OPTION]... [-n NAME] [-t TAG] [-f]`** is `new` followed by `add`.

**`update PACK ENTRY [SRC] [-S]`** replaces the content of one entry and keeps its properties and method.
- Without `SRC` the saved source path is used (see 2.4), relative to the folder of the pack. An entry without one fails with exit 1.
- With `SRC` and `-S` the saved source path becomes `SRC`.

**`set PACK ENTRY... ENTRY-OPTION...`** changes properties of every matching entry: `-d`, `-a`, `--run`, `-c`, `-e`/`--no-entry`, `-m`, `--src PATH`/`--no-src`. A new `-m` repacks the block. `-e` needs exactly one matching entry.

**`mv PACK ENTRY NEWPATH[@TAG]`** renames an entry, moves it to another existing tag, or both. A taken target is a conflict unless `-y`. Moving the entry point to another tag takes the mark from that tag's entry point.

**`rm PACK ENTRY...`** removes entries. Blocks no entry refers to are dropped when the pack is written.

**`x PACK [ENTRY...] [-d DIR] [-o]`** extracts entries; with no `ENTRY`, every entry of the default tag.
- By default into the current folder, by logical path; `-d DIR` into `DIR`.
- `-o` (or `--overwrite`) overwrites existing files; without it an existing file is a conflict.
- `--to-dest` runs the pack with `--batpak-extract` instead: every entry of the default tag goes to its own `dest` and `as`. It takes no `ENTRY`.

**`cat PACK ENTRY`** writes one entry to stdout.

**`ls PACK [ENTRY...] [-l] [-a]`** lists entries of the default tag; `-a` (or `--all`) lists every tag. `-l` adds the entry point mark, method, size, `dest` and `as`.

**`show PACK [ENTRY]`** prints the pack header (name, default tag, tags, entries, blocks, size), or every property of one entry with its block.

**`verify PACK`** decodes every block and checks its sha256.

**`ini PACK [-o FILE]`** prints the index as a manifest (section 7).

**`apply PACK FILE.ini`** creates `PACK` or brings it to the state the manifest describes.

### 2.2 Entry options

```
  -p, --prefix DIR     path inside the pack (default: the file name only)
  -r, --recursive      a folder: every file under it, paths kept
  -t, --tag TAG        tag of the new entries (default: the default tag)
  -m, --method M       raw | text | cab        (default: by extension, section 5)
  -d, --dest TEMPLATE  where it goes when run  (default: {cache})
  -a, --as TEMPLATE    file name there         (default: {path})
  -e, --entry          the stub runs this entry;  --no-entry clears it (set)
      --run HOW        auto | exe | cscript | wscript | pwsh | none
  -c, --check C        size | hash             (default: size)
  -x, --exclude GLOB   with -r: skip matching files (repeatable)
  -S, --save-src       remember where SRC was taken from (add, pack, update)
      --src PATH       set the remembered source path (set)
      --no-src         forget it (set)
```

- `-a` is `--all` for `ls`, and `-o` is `--overwrite` for `x` and `--output` for `ini`.
- `--run` has no short form: `cmd` labels ignore case, so `-r` and `-R` could not both exist.
- `-e` with `add` or `pack` needs exactly one file.

### 2.3 Tags

```
batpak tag PACK                        list tags with entry counts; * marks the default
batpak tag PACK add NEW [--from OLD]   new tag; --from copies OLD's entries (blocks shared)
batpak tag PACK mv OLD NEW             rename a tag
batpak tag PACK rm TAG                 remove a tag and its entries
batpak tag PACK default TAG            set the tag the stub runs
```

Removing the default tag needs `-y`; the pack is then left without a default tag and its stub refuses to run until `tag default` is set.

### 2.4 Saved source path

The source path enters a pack only on request: `-S` on `add`, `pack` or `update`, or `--src` on `set`.

- A source inside the folder of the pack is saved relative to that folder, any other as an absolute path, with `/` separators.
- `ini` prints `src=` and `save-src=1` for entries that have one.

## 3. Entry properties

| property | values | default |
|---|---|---|
| `dest` | template (section 4) | `{cache}` |
| `as` | template | `{path}` |
| `method` | `raw`, `text`, `cab` | by extension, section 5 |
| `run` | `auto`, `exe`, `cscript`, `wscript`, `pwsh`, `none` | `auto` |
| `entry` | set or not | not set |
| `check` | `size`, `hash` | `size` |
| `src` | saved source path, or none | none |

`run=auto` picks by the extension of the unpacked file: `exe`/`com` run directly, `bat`/`cmd` through `call`, `vbs`/`js`/`wsf` through `cscript //nologo`, `ps1` through `powershell -NoProfile -ExecutionPolicy Bypass -File`, anything else is not run.

At most one entry per tag is the entry point. A tag without one is unpacked and nothing is run.

## 4. Templates

`dest` and `as` are expanded when the pack runs, not when it is built.

| template | value |
|---|---|
| `{cache}` | `%LOCALAPPDATA%\batpak\{name}\{tag}` |
| `{tmp}` | `%TEMP%\batpak\{name}\{tag}` |
| `{here}` | the folder of the pack |
| `{name}` | name of the pack |
| `{tag}` | tag of the entry |
| `{path}` | logical path with `\` separators |
| `{file}`, `{stem}`, `{ext}` | last part of the path, without extension, extension with the dot |
| `%VAR%` | environment variable, stored literally |

A file name per version: `--as "{stem}-{tag}{ext}"` gives `ash-v0.3.0.vbs`.

To store `%VAR%` literally, it must reach `batpak` unexpanded: `^%TEMP^%` at the `cmd` prompt, `%%TEMP%%` in a batch file that runs `batpak` without `call`. A manifest keeps `%VAR%` as written.

## 5. Methods

| method | stored as | unpacked with | default for |
|---|---|---|---|
| `raw` | base64 | `certutil -decode` | — |
| `text` | plain text lines | `findstr` | `vbs js wsf ps1 cmd bat txt ini md inf reg csv json xml` |
| `cab` | the file in a cab (LZX), base64 | `certutil -decode`, `expand` | everything else |

- `text` needs no `certutil`. `certutil -decode` is a known living-off-the-land binary, and endpoint protection may block it or raise an alert.
- `text` is for 8-bit text (ASCII, ANSI, UTF-8). Unpacked, every line ends with CRLF, including the last one; the size and sha256 in the index are those of the unpacked text, not of the source file. Lines longer than about 8000 characters do not survive. UTF-16 files need `raw` or `cab`.
- An empty file is stored as a block with no lines, whatever the method; `certutil` cannot hash or encode empty files.

## 6. Pack file format

```
[stub]
[index: @rem lines]
[data: block lines]
```

- Line ends are CRLF.
- The stub ends with `exit /b`; nothing after it runs.

### 6.1 Index records

Fields are separated by `|`. An empty field is written as `-`, because `for /f` merges adjacent delimiters.

```
@rem bp/1|name=NAME|default=TAG|next=N
@rem bpt|TAG
@rem bpe|PATH|TAG|BLOCK|DEST|AS|RUN|ENTRY|CHECK|SRC
@rem bpb|BLOCK|METHOD|SHA256|SIZE
```

- `bp/1` — format version, pack name, default tag (`-` for none), the next unused block number.
- `bpt` — one line per tag.
- `bpe` — one entry. `ENTRY` is `entry` or `-`, `SRC` is a path or `-`.
- `bpb` — one block. `SHA256` and `SIZE` are of the unpacked content.

Example:

```
@rem bp/1|name=ash|default=v0.3.0|next=4
@rem bpt|v0.3.0
@rem bpe|bin/ash.vbs|v0.3.0|1|{cache}|{path}|cscript|entry|size|src/ash.vbs
@rem bpe|lib/x.vbs|v0.3.0|2|{cache}|{path}|auto|-|size|-
@rem bpb|1|text|<sha256>|<size>
@rem bpb|2|cab|<sha256>|<size>
```

### 6.2 Block lines

Every line of block `N` starts with a 12-character code: `N` in binary, most significant bit first, a tab for 1 and a space for 0. The rest of the line is 64 characters of base64, or one line of text for `text`.

- `findstr /b /c:"CODE"` cuts one block out of a pack of any size in one call (about 60 ms for 6 MB).
- `certutil -decode` skips leading spaces and tabs, so base64 lines decode as they are, without `BEGIN`/`END` lines. `text` lines lose the first 12 characters.
- Block numbers run from 1 to 4095 and are never reused within a pack, so a pack can be edited until 4095 blocks were made in its life.

Rejected alternatives: `certutil` refuses lines with any other prefix; `more +N` hangs after 65534 lines; `for /f "skip=N"` takes about 10 s for 6 MB.

### 6.3 Stub constraints

- `goto` and `call :label` search forward from the current line to the end of the file, then from the top. The stub's main code calls only forward, and all its labels stand before the data.
- The stub does not embed `argp`.
- `batpak` copies the stub from the lines between `@rem batpak-stub-begin` and `@rem batpak-stub-end` of its own file, so a pack always gets the stub of the `batpak` that last wrote it.

### 6.4 Editing

Every editing command rebuilds the whole pack: a new file is written next to `PACK` (stub, index, then the data of every used block: new blocks from work files, kept blocks with one `findstr` each), then it replaces `PACK` with `move`. A running pack must not be edited: `cmd` reads a batch file by offset.

## 7. Manifest — batpak.ini

```ini
# lines starting with # or ; are comments
name=ash
default=v0.3.0

[bin/ash.vbs@v0.3.0]
src=src/ash.vbs
save-src=1
run=cscript
entry=1

[lib/*@v0.3.0]
src=src/lib/
recursive=1
exclude=*.bak
```

- A section is an entry address, and every section names its tag. Keys before the first section describe the pack: `name`, `default`.
- Section keys: `src`, `recursive`, `exclude` (repeatable), `save-src`, `method`, `dest`, `as`, `run`, `check`, `entry`. `KEY=VALUE` with no spaces around `=`.
- `src` is relative to the folder of the manifest. A folder needs `recursive=1`; its files go under the section path without its trailing `*`.
- A section without `src` changes the properties of an entry the pack already has.
- `apply` adds and updates every entry the manifest names, removes every other entry, keeps only the tags the manifest names, and sets `default` (or keeps the old default if it survives, or takes the first tag). Unchanged content makes no new block.
- `ini` prints one section per entry, so `ini` followed by `apply` leaves a pack as it was.

## 8. Running a pack

```
ash.bat [ARG]...                     make sure the cache is filled, run the entry, return its exit code
ash.bat --batpak-where [PATH]        print where each entry (or one) goes
ash.bat --batpak-extract [-d DIR]    unpack only, run nothing; -d puts every entry in DIR
ash.bat --batpak-verify              hash every unpacked file
ash.bat --batpak-gc                  delete cached tags other than the default
ash.bat --batpak-info                name, default tag, entries
```

- `--batpak-*` options count only as the first argument; every other argument goes to the payload unchanged through `%*`.
- `BATPAK=extract|where|verify|gc|info` in the environment does the same without touching the arguments.

### 8.1 Cache

For each entry of the default tag:

1. Expand `dest` and `as`.
2. Check: the file exists and its size equals `SIZE`; with `check=hash`, its sha256 too.
3. Missing or different: cut the block out, decode it into `TARGET.RANDOM.tmp`, check its sha256, `move` it into place.

- There is no lock. Two copies unpacking at once each write their own temporary file; if the second `move` fails, the file already in place counts when its size matches.
- `{cache}` holds each tag in its own folder, so a new version never overwrites a running executable.

## 9. Exit codes

| code | meaning |
|---|---|
| 0 | done |
| 1 | nothing done; entry, tag or file not found; no saved source path |
| 2 | usage error |
| 3 | input/output error or sha256 mismatch |
| 4 | conflict or refusal: target exists, default tag removal without `-y`, pack cannot be replaced |

A running pack returns the exit code of its payload; its own errors use codes 3 and 4 with a message on stderr.

## 10. batget integration

Two changes to batget, both made in banix 0.1.3:

1. **Repository names.** batget finds only `*-in-batchfile-for-pm_batget`. A package written in another language and shipped as a pack, such as `ash-cli-in-vbscript-for-pm_batget`, needed the filter widened; batget now takes every `*-for-pm_batget`.
2. **Release assets.** A pack is a build output and is not committed. The record field `asset | ash.bat` makes batget download `releases/download/<tag>/<asset>` and check it against the release's `SHA256SUMS`, as it already does for tagged installs.

Release flow: sources → `batpak apply ash.bat batpak.ini` in CI → `ash.bat` and `SHA256SUMS` attached to the release → `batget install ash`.

## 11. Performance

Measured on Windows 11 with a 6 MB random file and `raw`:

| step | time |
|---|---|
| pack | 7.6 s |
| extract | 1.0 s |
| first run of a small pack (unpack + `cscript`) | 0.5–0.9 s |
| run with a filled cache | 0.2–0.7 s, mostly the payload host |

Encoding is one `echo` per base64 line and is the slow part; decoding is one `findstr` and one `certutil` per block.

## 12. Not done

- `cab:GROUP` (several files in one cab block).
- Renumbering blocks when a pack reaches block 4095.
- `x --to-dest` with a selection of entries.
