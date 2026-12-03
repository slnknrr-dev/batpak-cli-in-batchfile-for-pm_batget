@rem batpak([-y] [-q] command pack [arg...]): N in env:ERRORLEVEL
@rem   createAndEditSelfExtractingBatchPacks(options, command, pack, arguments)
:batpak
@for /f "delims==" %%V in ('@set .bp. 2^>NUL') do @set "%%V="
@set ".argp.code=2"
@goto .argp.parse

@rem arg: -y --yes
:arg[-y][--yes]
@set ".bp.yes=1"&@goto .argp.next

@rem arg: -q --quiet
:arg[-q][--quiet]
@set ".bp.quiet=1"&@goto .argp.next

@rem arg: -r --recursive
:arg[-r][--recursive]
@set ".bp.rec=1"&@goto .argp.next

@rem arg: -e --entry
:arg[-e][--entry]
@set ".bp.o.e=entry"&@goto .argp.next

@rem arg: --no-entry
:arg[--no-entry]
@set ".bp.o.e=-"&@goto .argp.next

@rem arg: -S --save-src
:arg[-S][--save-src]
@set ".bp.savesrc=1"&@goto .argp.next

@rem arg: --no-src
:arg[--no-src]
@set ".bp.o.src=-"&@goto .argp.next

@rem arg: -f --force
:arg[-f][--force]
@set ".bp.force=1"&@goto .argp.next

@rem arg: -l --long
:arg[-l][--long]
@set ".bp.long=1"&@goto .argp.next

@rem arg: --all
:arg[--all]
@set ".bp.all=1"&@goto .argp.next

@rem arg: --to-dest
:arg[--to-dest]
@set ".bp.todest=1"&@goto .argp.next

@rem arg: --overwrite
:arg[--overwrite]
@set ".bp.over=1"&@goto .argp.next

@rem arg: -a, a flag for ls and a value elsewhere
:arg[-a]
@call :bp.argv 1
  @if /i "%.bp.a%" == "ls" (@set ".bp.all=1"&@goto .argp.next)
@set ".bp.k=a"&@goto bp.val

@rem arg: -o, a flag for x and a value elsewhere
:arg[-o]
@call :bp.argv 1
  @if /i "%.bp.a%" == "x" (@set ".bp.over=1"&@goto .argp.next)
@set ".bp.k=o"&@goto bp.val

@rem arg: options with a value
:arg[-n][--name]
@set ".bp.k=n"&@goto bp.val
:arg[-t][--tag]
@set ".bp.k=t"&@goto bp.val
:arg[-m][--method]
@set ".bp.k=m"&@goto bp.val
:arg[-d][--dest][--dir]
@set ".bp.k=d"&@goto bp.val
:arg[--as]
@set ".bp.k=a"&@goto bp.val
:arg[-c][--check]
@set ".bp.k=c"&@goto bp.val
:arg[-p][--prefix]
@set ".bp.k=p"&@goto bp.val
:arg[--run]
@set ".bp.k=run"&@goto bp.val
:arg[--src]
@set ".bp.k=src"&@goto bp.val
:arg[--from]
@set ".bp.k=from"&@goto bp.val
:arg[--output]
@set ".bp.k=o"&@goto bp.val
:arg[-x][--exclude]
@set /a ".bp.xn+=1"
@set ".bp.k=x[%.bp.xn%]"&@goto bp.val
  :bp.val
@set ".argp.ret=bp.val.got"&@goto .argp.take
  :bp.val.got
  @if defined .argp.end (@goto .argp.need)
@set .bp.o.%.bp.k%=%.argp.e%
@goto .argp.next

@rem arg: -h --help
:arg[-h][--help]
@echo Usage: %~n0 [-y] [-q] COMMAND PACK [ARG]...
@echo Create and edit self-extracting batch packs.
@echo(
@echo   new     PACK [-n NAME] [-t TAG]             empty pack: stub and index only
@echo   add     PACK SRC... [ENTRY-OPTION]...       add files; a folder with -r
@echo   pack    PACK SRC... [ENTRY-OPTION]...       new + add; -f overwrites PACK
@echo   update  PACK ENTRY [SRC] [-S]               new content for an entry
@echo   set     PACK ENTRY... ENTRY-OPTION...       change entry properties
@echo   mv      PACK ENTRY NEWPATH[@TAG]            rename or retag an entry
@echo   rm      PACK ENTRY...                       remove entries
@echo   x       PACK [ENTRY...] [-d DIR] [-o]       extract; --to-dest as the pack would
@echo   cat     PACK ENTRY                          one entry to stdout
@echo   ls      PACK [ENTRY...] [-l] [-a]           list entries
@echo   show    PACK [ENTRY]                        pack header, or one entry in full
@echo   verify  PACK                                check every block against its sha256
@echo   tag     PACK [add NEW [--from OLD] ^| mv OLD NEW ^| rm TAG ^| default TAG]
@echo   ini     PACK [-o FILE]                      print the index as batpak.ini
@echo   apply   PACK FILE.ini                       build or update PACK from batpak.ini
@echo(
@echo ENTRY is PATH[@TAG]; PATH may hold * and ?; no @TAG means the default tag.
@echo(
@echo Entry options:
@echo   -p, --prefix DIR     path inside the pack (default: the file name only)
@echo   -r, --recursive      a folder: every file under it, paths kept
@echo   -t, --tag TAG        tag of the new entries (default: the default tag)
@echo   -m, --method M       raw, text or cab (default: text for scripts, else cab)
@echo   -d, --dest TEMPLATE  where it goes when run (default: {cache})
@echo   -a, --as TEMPLATE    file name there (default: {path})
@echo   -e, --entry          the pack runs this entry; --no-entry clears it
@echo       --run HOW        auto, exe, cscript, wscript, pwsh or none
@echo   -c, --check C        size or hash (default: size)
@echo   -x, --exclude GLOB   with -r: skip matching files (repeatable)
@echo   -S, --save-src       remember where SRC was taken from; --no-src forgets it
@echo       --src PATH       set the remembered source path (set only)
@echo(
@echo Templates: {cache} {tmp} {here} {name} {tag} {path} {file} {stem} {ext} %%VAR%%
@echo(
@echo   -y, --yes       answer yes to every question
@echo   -q, --quiet     print only errors
@echo   -h, --help      display this help and exit
@echo       --version   output version information and exit
@goto .argp.stop

@rem arg: --version
:arg[--version]
@echo %~n0 (banix) 0.1.2
@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   runOneCommandOnOnePack()
:main
@set ".bp.rc=0"&@set ".bp.self=%~f0"&@if NOT defined .bp.xn @set ".bp.xn=0"
  @if NOT exist "%~f0" (@for %%E in (.cmd .bat) do @if exist "%~f0%%E" @set ".bp.self=%~f0%%E")
@set ".bp.q.h=@rem bp/1|"&@set ".bp.q.t=@rem bpt|"&@set ".bp.q.e=@rem bpe|"&@set ".bp.q.b=@rem bpb|"
@set ".bp.empty=e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
@call :bp.argv 1
@set ".bp.cmd=%.bp.a%"
  @if NOT defined .bp.cmd (@set ".bp.err=missing command"&@set ".bp.rc=2"&@goto main.out)
@set ".bp.known="
@for %%C in (new add pack update set mv rm x cat ls show verify tag ini apply) do @if /i "%.bp.cmd%" == "%%C" @set ".bp.cmd=%%C"&@set ".bp.known=1"
  @if NOT defined .bp.known (@set ".bp.err=unknown command '%.bp.cmd%'"&@set ".bp.rc=2"&@goto main.out)
@call :bp.argv 2
@set ".bp.pk=%.bp.a%"
  @if NOT defined .bp.pk (@set ".bp.err=%.bp.cmd%: missing PACK"&@set ".bp.rc=2"&@goto main.out)
@for %%P in ("%.bp.pk%") do @set ".bp.pk=%%~fP"&@set ".bp.pd=%%~dpP"
@set ".bp.pd=%.bp.pd:~0,-1%"
  @if /i "%.bp.pk%" == "%.bp.self%" (@set ".bp.err=%.bp.pk% is %~n0 itself"&@set ".bp.rc=4"&@goto main.out)
@call :bp.tmp.new
@call :bp.c.%.bp.cmd%
  :main.out
  @if defined .bp.tmp (@rd /s /q "%.bp.tmp%" >NUL 2>NUL)
  @if defined .bp.err (@for /f "delims=" %%E in ("%.bp.err%") do @echo(%~n0: %%E>&2)
  @if "%.bp.rc%" == "2" @if defined .bp.err (@echo(Try '%~n0 --help' for more information.>&2)
@set "ERRORLEVEL=%.bp.rc%"&@call :bp.clean&@goto .std.err.out

@rem bp.c.new(): void in env:.bp.err .bp.rc
@rem   writeEmptyPack()
:bp.c.new
  @if %argc% GTR 2 (@call :bp.extra 3&@goto :eof)
@call :bp.fresh
  @if defined .bp.err (@goto :eof)
@goto bp.save

@rem bp.c.pack(): void in env:.bp.err .bp.rc
@rem   writeNewPackWithFiles()
:bp.c.pack
@call :bp.fresh
  @if defined .bp.err (@goto :eof)
@call :bp.add.all
  @if defined .bp.err (@goto :eof)
@goto bp.save

@rem bp.c.add(): void in env:.bp.err .bp.rc
@rem   addFilesToPack()
:bp.c.add
@call :bp.load
  @if defined .bp.err (@goto :eof)
@call :bp.add.all
  @if defined .bp.err (@goto :eof)
@goto bp.save

@rem bp.c.ls(): void in env:.bp.err .bp.rc
@rem   listSelectedEntries()
:bp.c.ls
@call :bp.load
  @if defined .bp.err (@goto :eof)
@call :bp.select 3
  @if defined .bp.err (@goto :eof)
@for /l %%I in (1,1,%.bp.en%) do @if defined .bp.sel[%%I] @call :bp.ls.one %%I
@goto :eof
  :bp.ls.one
@call :bp.eget %1
  @if NOT defined .bp.long (@for /f "delims=" %%L in ("%.bp.f.path%@%.bp.f.tag%") do @echo(%%L)
  @if NOT defined .bp.long (@goto :eof)
@call :bp.get .bp.b.%.bp.f.blk%
@for /f "tokens=1,3 delims=|" %%A in ("%.bp.t%") do @set ".bp.f.m=%%A"&@set ".bp.f.z=%%B"
@set ".bp.f.m=%.bp.f.m%     "&@set ".bp.f.z=          %.bp.f.z%"
@set ".bp.f.e=%.bp.f.ent%"
  @if "%.bp.f.e%" == "-" (@set ".bp.f.e= ")
  @if "%.bp.f.e%" == "entry" (@set ".bp.f.e=*")
@setlocal EnableDelayedExpansion
@echo(!.bp.f.e! !.bp.f.m:~0,5! !.bp.f.z:~-10! !.bp.f.path!@!.bp.f.tag!  !.bp.f.dest!\!.bp.f.as!
@endlocal
@goto :eof

@rem bp.c.x(): void in env:.bp.err .bp.rc
@rem   extractSelectedEntries()
:bp.c.x
@call :bp.load
  @if defined .bp.err (@goto :eof)
  @if defined .bp.todest (@goto bp.x.dest)
@call :bp.select 3
  @if defined .bp.err (@goto :eof)
@set ".bp.out=%CD%"
  @if defined .bp.o.d (@for %%D in ("%.bp.o.d%") do @set ".bp.out=%%~fD")
@for /l %%I in (1,1,%.bp.en%) do @if defined .bp.sel[%%I] @if NOT defined .bp.err @call :bp.x.one %%I
@goto :eof
  :bp.x.one
@call :bp.eget %1
@set ".bp.to=%.bp.out%\%.bp.f.path:/=\%"
  @if exist "%.bp.to%" @if NOT defined .bp.over (@set ".bp.err=%.bp.to% exists; use -o to overwrite"&@set ".bp.rc=4"&@goto :eof)
@for %%F in ("%.bp.to%") do @if NOT exist "%%~dpF" @md "%%~dpF" >NUL 2>NUL
@call :bp.blk.out %.bp.f.blk% "%.bp.to%"
  @if NOT defined .bp.err @if NOT defined .bp.quiet (@for /f "delims=" %%L in ("%.bp.f.path%@%.bp.f.tag%") do @echo(%%L)
@goto :eof
  :bp.x.dest
  @if %argc% GTR 2 (@set ".bp.err=x --to-dest takes no ENTRY; it extracts the default tag"&@set ".bp.rc=2"&@goto :eof)
@call "%.bp.pk%" --batpak-extract
@set ".bp.rc=%ERRORLEVEL%"
@goto :eof

@rem bp.c.cat(): void in env:.bp.err .bp.rc
@rem   writeOneEntryToStdout()
:bp.c.cat
@call :bp.load
  @if defined .bp.err (@goto :eof)
@call :bp.select.one 3
  @if defined .bp.err (@goto :eof)
@call :bp.eget %.bp.one%
@call :bp.blk.out %.bp.f.blk% "%.bp.tmp%\cat.out"
  @if defined .bp.err (@goto :eof)
@type "%.bp.tmp%\cat.out"
@goto :eof

@rem bp.c.show(): void in env:.bp.err .bp.rc
@rem   printPackHeaderOrOneEntry()
:bp.c.show
@call :bp.load
  @if defined .bp.err (@goto :eof)
  @if %argc% GTR 2 (@goto bp.show.entry)
@set ".bp.n=0"&@set ".bp.m=0"
@for /l %%I in (1,1,%.bp.en%) do @if defined .bp.e[%%I] @set /a ".bp.n+=1"
@for /f "delims==" %%B in ('@set .bp.b. 2^>NUL') do @set /a ".bp.m+=1"
@for %%P in ("%.bp.pk%") do @set ".bp.sz=%%~zP"
@echo(name     %.bp.name%
@echo(default  %.bp.def%
@set ".bp.l="
@for /f "delims==" %%T in ('@set .bp.tg. 2^>NUL') do @set ".bp.x=%%T"&@call :bp.show.tag
@echo(tags    %.bp.l%
@echo(entries  %.bp.n%
@echo(blocks   %.bp.m%
@echo(size     %.bp.sz%
@goto :eof
  :bp.show.tag
@set ".bp.l=%.bp.l% %.bp.x:~7%"
@goto :eof
  :bp.show.entry
@call :bp.select.one 3
  @if defined .bp.err (@goto :eof)
@call :bp.eget %.bp.one%
@call :bp.get .bp.b.%.bp.f.blk%
@for /f "tokens=1-3 delims=|" %%A in ("%.bp.t%") do @set ".bp.f.m=%%A"&@set ".bp.f.h=%%B"&@set ".bp.f.z=%%C"
@setlocal EnableDelayedExpansion
@echo(path     !.bp.f.path!
@echo(tag      !.bp.f.tag!
@echo(dest     !.bp.f.dest!
@echo(as       !.bp.f.as!
@echo(run      !.bp.f.run!
@echo(entry    !.bp.f.ent!
@echo(check    !.bp.f.chk!
@echo(src      !.bp.f.src!
@echo(block    !.bp.f.blk!
@echo(method   !.bp.f.m!
@echo(size     !.bp.f.z!
@echo(sha256   !.bp.f.h!
@endlocal
@goto :eof

@rem bp.c.verify(): void in env:.bp.err .bp.rc
@rem   decodeEveryBlockAndCheckItsHash()
:bp.c.verify
@call :bp.load
  @if defined .bp.err (@goto :eof)
@set ".bp.bad=0"
@for /f "delims==" %%B in ('@set .bp.b. 2^>NUL') do @set ".bp.x=%%B"&@call :bp.verify.one
  @if NOT "%.bp.bad%" == "0" (@set ".bp.err=%.bp.bad% block(s) do not match their sha256"&@set ".bp.rc=3"&@goto :eof)
  @if NOT defined .bp.quiet (@echo(all blocks match)
@goto :eof
  :bp.verify.one
@set ".bp.id=%.bp.x:~6%"
@call :bp.blk.out %.bp.id% "%.bp.tmp%\v.out"
  @if NOT defined .bp.err (@goto :eof)
@echo(block %.bp.id%: %.bp.err%
@set ".bp.err="&@set ".bp.rc=0"&@set /a ".bp.bad+=1"
@goto :eof

@rem bp.c.rm(): void in env:.bp.err .bp.rc
@rem   removeSelectedEntries()
:bp.c.rm
@call :bp.load
  @if defined .bp.err (@goto :eof)
  @if %argc% LSS 3 (@set ".bp.err=rm: missing ENTRY"&@set ".bp.rc=2"&@goto :eof)
@call :bp.select 3
  @if defined .bp.err (@goto :eof)
@for /l %%I in (1,1,%.bp.en%) do @if defined .bp.sel[%%I] @call :bp.rm.one %%I
@goto bp.save
  :bp.rm.one
  @if NOT defined .bp.quiet (@call :bp.eget %1)
  @if NOT defined .bp.quiet (@for /f "delims=" %%L in ("removed %.bp.f.path%@%.bp.f.tag%") do @echo(%%L)
@set ".bp.e[%1]="
@goto :eof

@rem bp.c.mv(): void in env:.bp.err .bp.rc
@rem   renameOrRetagOneEntry()
:bp.c.mv
@call :bp.load
  @if defined .bp.err (@goto :eof)
  @if NOT "%argc%" == "4" (@set ".bp.err=usage: %~n0 mv PACK ENTRY NEWPATH[@TAG]"&@set ".bp.rc=2"&@goto :eof)
@call :bp.select.one 3
  @if defined .bp.err (@goto :eof)
@call :bp.eget %.bp.one%
@call :bp.argv 4
@call :bp.addr "%.bp.a%"
  @if NOT defined .bp.at (@set ".bp.at=%.bp.f.tag%")
  @if NOT defined .bp.tg.%.bp.at% (@set ".bp.err=no tag %.bp.at%; make it with: %~n0 tag PACK add %.bp.at%"&@set ".bp.rc=1"&@goto :eof)
@call :bp.find "%.bp.ap%" "%.bp.at%"
  @if "%.bp.fi%" == "%.bp.one%" (@goto :eof)
  @if defined .bp.fi @if NOT defined .bp.yes (@set ".bp.err=%.bp.ap%@%.bp.at% exists; use -y to replace it"&@set ".bp.rc=4"&@goto :eof)
  @if defined .bp.fi (@set ".bp.e[%.bp.fi%]=")
@call :bp.eget %.bp.one%
  @if "%.bp.f.ent%" == "entry" @if /i NOT "%.bp.at%" == "%.bp.f.tag%" (@call :bp.entry.clear "%.bp.at%")
@call :bp.eget %.bp.one%
@set ".bp.f.path=%.bp.ap%"&@set ".bp.f.tag=%.bp.at%"
@call :bp.eput %.bp.one%
@goto bp.save

@rem bp.c.set(): void in env:.bp.err .bp.rc
@rem   changePropertiesOfSelectedEntries()
:bp.c.set
@call :bp.load
  @if defined .bp.err (@goto :eof)
  @if %argc% LSS 3 (@set ".bp.err=set: missing ENTRY"&@set ".bp.rc=2"&@goto :eof)
@set ".bp.any="
@for %%K in (d a run c e src m) do @if defined .bp.o.%%K @set ".bp.any=1"
  @if defined .bp.savesrc (@set ".bp.err=set takes --src PATH, not -S"&@set ".bp.rc=2"&@goto :eof)
  @if NOT defined .bp.any (@set ".bp.err=set: nothing to change; give an entry option"&@set ".bp.rc=2"&@goto :eof)
@call :bp.opts.check
  @if defined .bp.err (@goto :eof)
@call :bp.select 3
  @if defined .bp.err (@goto :eof)
  @if "%.bp.o.e%" == "entry" @if NOT "%.bp.sn%" == "1" (@set ".bp.err=-e marks one entry, but %.bp.sn% entries match"&@set ".bp.rc=2"&@goto :eof)
@for /l %%I in (1,1,%.bp.en%) do @if defined .bp.sel[%%I] @if NOT defined .bp.err @call :bp.set.one %%I
  @if defined .bp.err (@goto :eof)
@goto bp.save
  :bp.set.one
@call :bp.eget %1
  @if "%.bp.o.e%" == "entry" (@call :bp.entry.clear "%.bp.f.tag%")
@call :bp.eget %1
  @if defined .bp.o.d (@set ".bp.f.dest=%.bp.o.d%")
  @if defined .bp.o.a (@set ".bp.f.as=%.bp.o.a%")
  @if defined .bp.o.run (@set ".bp.f.run=%.bp.o.run%")
  @if defined .bp.o.c (@set ".bp.f.chk=%.bp.o.c%")
  @if defined .bp.o.e (@set ".bp.f.ent=%.bp.o.e%")
  @if defined .bp.o.src (@set ".bp.f.src=%.bp.o.src%")
  @if defined .bp.o.m (@call :bp.set.method)
  @if defined .bp.err (@goto :eof)
@call :bp.eput %1
@goto :eof
  :bp.set.method
@call :bp.get .bp.b.%.bp.f.blk%
@for /f "tokens=1 delims=|" %%A in ("%.bp.t%") do @if /i "%%A" == "%.bp.o.m%" (@goto :eof)
@call :bp.blk.out %.bp.f.blk% "%.bp.tmp%\re.%.bp.f.blk%"
  @if defined .bp.err (@goto :eof)
@call :bp.blk.make "%.bp.tmp%\re.%.bp.f.blk%" %.bp.o.m%
  @if defined .bp.err (@goto :eof)
@set ".bp.f.blk=%.bp.nb%"
@goto :eof

@rem bp.c.update(): void in env:.bp.err .bp.rc
@rem   replaceContentOfOneEntry()
:bp.c.update
@call :bp.load
  @if defined .bp.err (@goto :eof)
  @if %argc% LSS 3 (@set ".bp.err=update: missing ENTRY"&@set ".bp.rc=2"&@goto :eof)
  @if %argc% GTR 4 (@call :bp.extra 5&@goto :eof)
@call :bp.select.one 3
  @if defined .bp.err (@goto :eof)
@call :bp.eget %.bp.one%
@call :bp.argv 4
@set ".bp.s=%.bp.a%"
  @if NOT defined .bp.s @if defined .bp.savesrc (@set ".bp.err=update: -S needs SRC"&@set ".bp.rc=2"&@goto :eof)
  @if NOT defined .bp.s (@set ".bp.s=%.bp.f.src%")
  @if "%.bp.s%" == "-" (@set ".bp.err=%.bp.f.path%@%.bp.f.tag% has no saved source path; give SRC"&@set ".bp.rc=1"&@goto :eof)
@pushd "%.bp.pd%"
@for %%F in ("%.bp.s%") do @set ".bp.sf=%%~fF"
@popd
  @if NOT exist "%.bp.sf%" (@set ".bp.err=%.bp.s%: no such file"&@set ".bp.rc=1"&@goto :eof)
@call :bp.get .bp.b.%.bp.f.blk%
@for /f "tokens=1 delims=|" %%A in ("%.bp.t%") do @set ".bp.mm=%%A"
@call :bp.blk.make "%.bp.sf%" %.bp.mm%
  @if defined .bp.err (@goto :eof)
@set ".bp.f.blk=%.bp.nb%"
  @if defined .bp.savesrc (@call :bp.src.of "%.bp.sf%")
  @if defined .bp.savesrc (@set ".bp.f.src=%.bp.so%")
@call :bp.eput %.bp.one%
  @if NOT defined .bp.quiet (@for /f "delims=" %%L in ("updated %.bp.f.path%@%.bp.f.tag%") do @echo(%%L)
@goto bp.save

@rem bp.c.tag(): void in env:.bp.err .bp.rc
@rem   listOrEditTags()
:bp.c.tag
@call :bp.load
  @if defined .bp.err (@goto :eof)
@call :bp.argv 3
@set ".bp.sub=%.bp.a%"
@call :bp.argv 4
@set ".bp.t1=%.bp.a%"
@call :bp.argv 5
@set ".bp.t2=%.bp.a%"
  @if NOT defined .bp.sub (@goto bp.tag.list)
@set ".bp.known="
@for %%S in (add mv rm default) do @if /i "%.bp.sub%" == "%%S" @set ".bp.known=1"
  @if NOT defined .bp.known (@set ".bp.err=tag: unknown subcommand '%.bp.sub%'"&@set ".bp.rc=2"&@goto :eof)
  @if NOT defined .bp.t1 (@set ".bp.err=tag %.bp.sub%: missing TAG"&@set ".bp.rc=2"&@goto :eof)
@goto bp.tag.%.bp.sub%
  :bp.tag.list
@for /f "delims==" %%T in ('@set .bp.tg. 2^>NUL') do @set ".bp.x=%%T"&@call :bp.tag.row
@goto :eof
  :bp.tag.row
@set ".bp.x=%.bp.x:~7%"&@set ".bp.n=0"
@for /l %%I in (1,1,%.bp.en%) do @call :bp.tag.count %%I
@set ".bp.mk= "
  @if /i "%.bp.x%" == "%.bp.def%" (@set ".bp.mk=*")
@echo(%.bp.mk% %.bp.x% (%.bp.n% entries)
@goto :eof
  :bp.tag.count
@call :bp.eget %1
  @if /i "%.bp.f.tag%" == "%.bp.x%" (@set /a ".bp.n+=1")
@goto :eof
  :bp.tag.add
  @if defined .bp.t2 (@call :bp.extra 5&@goto :eof)
@call :bp.name.check "%.bp.t1%" tag
  @if defined .bp.err (@goto :eof)
  @if defined .bp.tg.%.bp.t1% (@set ".bp.err=tag %.bp.t1% exists"&@set ".bp.rc=4"&@goto :eof)
  @if defined .bp.o.from @if NOT defined .bp.tg.%.bp.o.from% (@set ".bp.err=no tag %.bp.o.from%"&@set ".bp.rc=1"&@goto :eof)
@set ".bp.tg.%.bp.t1%=1"
  @if NOT defined .bp.def (@set ".bp.def=%.bp.t1%")
@set ".bp.en0=%.bp.en%"
  @if defined .bp.o.from (@for /l %%I in (1,1,%.bp.en0%) do @call :bp.tag.copy %%I)
@goto bp.save
  :bp.tag.copy
@call :bp.eget %1
  @if /i NOT "%.bp.f.tag%" == "%.bp.o.from%" (@goto :eof)
@set ".bp.f.tag=%.bp.t1%"&@set /a ".bp.en+=1"
@call :bp.eput %.bp.en%
@goto :eof
  :bp.tag.mv
  @if NOT defined .bp.t2 (@set ".bp.err=tag mv: missing NEW"&@set ".bp.rc=2"&@goto :eof)
  @if NOT defined .bp.tg.%.bp.t1% (@set ".bp.err=no tag %.bp.t1%"&@set ".bp.rc=1"&@goto :eof)
@call :bp.name.check "%.bp.t2%" tag
  @if defined .bp.err (@goto :eof)
  @if defined .bp.tg.%.bp.t2% (@set ".bp.err=tag %.bp.t2% exists"&@set ".bp.rc=4"&@goto :eof)
@set ".bp.tg.%.bp.t1%="&@set ".bp.tg.%.bp.t2%=1"
  @if /i "%.bp.def%" == "%.bp.t1%" (@set ".bp.def=%.bp.t2%")
@for /l %%I in (1,1,%.bp.en%) do @call :bp.tag.ren %%I
@goto bp.save
  :bp.tag.ren
@call :bp.eget %1
  @if /i NOT "%.bp.f.tag%" == "%.bp.t1%" (@goto :eof)
@set ".bp.f.tag=%.bp.t2%"
@call :bp.eput %1
@goto :eof
  :bp.tag.rm
  @if defined .bp.t2 (@call :bp.extra 5&@goto :eof)
  @if NOT defined .bp.tg.%.bp.t1% (@set ".bp.err=no tag %.bp.t1%"&@set ".bp.rc=1"&@goto :eof)
  @if /i "%.bp.def%" == "%.bp.t1%" @if NOT defined .bp.yes (@set ".bp.err=%.bp.t1% is the default tag; use -y to remove it anyway"&@set ".bp.rc=4"&@goto :eof)
@set ".bp.tg.%.bp.t1%="
  @if /i "%.bp.def%" == "%.bp.t1%" (@set ".bp.def=")
@for /l %%I in (1,1,%.bp.en%) do @call :bp.tag.drop %%I
@goto bp.save
  :bp.tag.drop
@call :bp.eget %1
  @if /i "%.bp.f.tag%" == "%.bp.t1%" (@set ".bp.e[%1]=")
@goto :eof
  :bp.tag.default
  @if defined .bp.t2 (@call :bp.extra 5&@goto :eof)
  @if NOT defined .bp.tg.%.bp.t1% (@set ".bp.err=no tag %.bp.t1%"&@set ".bp.rc=1"&@goto :eof)
@for /f "delims==" %%T in ('@set .bp.tg. 2^>NUL') do @set ".bp.x=%%T"&@call :bp.tag.case
@goto bp.save
  :bp.tag.case
  @if /i "%.bp.x:~7%" == "%.bp.t1%" (@set ".bp.def=%.bp.x:~7%")
@goto :eof

@rem bp.c.ini(): void in env:.bp.err .bp.rc
@rem   printIndexAsManifest()
:bp.c.ini
@call :bp.load
  @if defined .bp.err (@goto :eof)
  @if %argc% GTR 2 (@call :bp.extra 3&@goto :eof)
  @if NOT defined .bp.o.o (@goto bp.ini.out)
@for %%F in ("%.bp.o.o%") do @set ".bp.io=%%~fF"
@call :bp.ini.out >"%.bp.io%"
  @if errorlevel 1 (@set ".bp.err=cannot write %.bp.io%"&@set ".bp.rc=3")
@goto :eof
  :bp.ini.out
@echo(name=%.bp.name%
@echo(default=%.bp.def%
@for /l %%I in (1,1,%.bp.en%) do @call :bp.ini.e %%I
@exit /b 0
  :bp.ini.e
@call :bp.eget %1
  @if NOT defined .bp.f.path (@goto :eof)
@call :bp.get .bp.b.%.bp.f.blk%
@for /f "tokens=1 delims=|" %%A in ("%.bp.t%") do @set ".bp.f.m=%%A"
@setlocal EnableDelayedExpansion
@echo(
@echo([!.bp.f.path!@!.bp.f.tag!]
@if NOT "!.bp.f.src!" == "-" echo(src=!.bp.f.src!
@if NOT "!.bp.f.src!" == "-" echo(save-src=1
@echo(method=!.bp.f.m!
@echo(dest=!.bp.f.dest!
@echo(as=!.bp.f.as!
@echo(run=!.bp.f.run!
@echo(check=!.bp.f.chk!
@if "!.bp.f.ent!" == "entry" echo(entry=1
@endlocal
@goto :eof

@rem bp.c.apply(): void in env:.bp.err .bp.rc
@rem   bringPackToStateOfManifest()
:bp.c.apply
  @if NOT "%argc%" == "3" (@set ".bp.err=usage: %~n0 apply PACK FILE.ini"&@set ".bp.rc=2"&@goto :eof)
@call :bp.argv 3
@for %%F in ("%.bp.a%") do @set ".bp.ini=%%~fF"&@set ".bp.idir=%%~dpF"
  @if NOT exist "%.bp.ini%" (@set ".bp.err=%.bp.a%: no such file"&@set ".bp.rc=1"&@goto :eof)
@set ".bp.idir=%.bp.idir:~0,-1%"
@call :bp.ini.read
  @if "%.bp.mn%" == "0" (@set ".bp.err=%.bp.a% has no [PATH@TAG] section"&@set ".bp.rc=2"&@goto :eof)
  @if exist "%.bp.pk%" (@call :bp.load) else (@set ".bp.force=1"&@set ".bp.o.n=%.bp.mi.name%"&@call :bp.fresh)
  @if defined .bp.err (@goto :eof)
  @if defined .bp.mi.name (@call :bp.name.check "%.bp.mi.name%" name)
  @if defined .bp.err (@goto :eof)
  @if defined .bp.mi.name (@set ".bp.name=%.bp.mi.name%")
@for /f "delims==" %%V in ('@set .bp.tg. 2^>NUL') do @set "%%V="
@set ".bp.yes=1"
@for /l %%K in (1,1,%.bp.mn%) do @if NOT defined .bp.err @call :bp.apply.sec %%K
  @if defined .bp.err (@goto :eof)
@for /l %%I in (1,1,%.bp.en%) do @if defined .bp.e[%%I] @if NOT defined .bp.claim[%%I] @call :bp.rm.one %%I
  @if defined .bp.mi.default (@set ".bp.def=%.bp.mi.default%")
  @if defined .bp.mi.default @if NOT defined .bp.tg.%.bp.mi.default% (@set ".bp.err=default=%.bp.mi.default% has no section"&@set ".bp.rc=2"&@goto :eof)
  @if defined .bp.def @if NOT defined .bp.tg.%.bp.def% (@set ".bp.def=")
  @if NOT defined .bp.def (@for /f "delims==" %%T in ('@set .bp.tg. 2^>NUL') do @if NOT defined .bp.def @set ".bp.x=%%T"&@call :bp.tag.case.first)
@goto bp.save
  :bp.tag.case.first
@set ".bp.def=%.bp.x:~7%"
@goto :eof

@rem bp.applySec(k): void in env:.bp.err .bp.rc
@rem   addOrUpdateEntriesOfManifestSection(sectionIndex)
:bp.apply.sec
@for /f "delims==" %%V in ('@set .bp.o. 2^>NUL') do @set "%%V="
@set ".bp.savesrc="&@set ".bp.rec="&@set ".bp.xn=0"&@set ".bp.m0="&@set ".bp.px="
@call :bp.get .bp.m[%1].addr
@set ".bp.sec=%.bp.t%"
@call :bp.addr "%.bp.sec%"
  @if NOT defined .bp.at (@set ".bp.err=[%.bp.sec%]: a section is PATH@TAG"&@set ".bp.rc=2"&@goto :eof)
@call :bp.name.check "%.bp.at%" tag
  @if defined .bp.err (@goto :eof)
@set ".bp.tt=%.bp.at%"&@set ".bp.tg.%.bp.at%=1"
@for %%K in (method:m dest:d as:a run:run check:c) do @for /f "tokens=1,2 delims=:" %%A in ("%%K") do @call :bp.apply.key %1 %%A %%B
@call :bp.get .bp.m[%1].entry
  @if "%.bp.t%" == "1" (@set ".bp.o.e=entry")
@call :bp.get .bp.m[%1].recursive
  @if "%.bp.t%" == "1" (@set ".bp.rec=1")
@call :bp.get .bp.m[%1].save-src
  @if "%.bp.t%" == "1" (@set ".bp.savesrc=1")
@call :bp.get .bp.mx.%1
  @if defined .bp.t (@set ".bp.xn=%.bp.t%")
@for /l %%X in (1,1,%.bp.xn%) do @call :bp.apply.x %1 %%X
@call :bp.opts.check
  @if defined .bp.err (@goto :eof)
  @if defined .bp.o.m (@set ".bp.m0=%.bp.o.m%")
@call :bp.get .bp.m[%1].src
  @if NOT defined .bp.t (@goto bp.apply.props)
@pushd "%.bp.idir%"
@for %%F in ("%.bp.t%") do @set ".bp.sf=%%~fF"&@set ".bp.sa=%%~aF"
@popd
  @if NOT exist "%.bp.sf%" (@set ".bp.err=[%.bp.sec%]: src %.bp.t% does not exist"&@set ".bp.rc=1"&@goto :eof)
  @if /i "%.bp.sa:~0,1%" == "d" (@goto bp.apply.dir)
@set ".bp.rel=%.bp.ap%"
@goto bp.add.file
  :bp.apply.dir
  @if NOT defined .bp.rec (@set ".bp.err=[%.bp.sec%]: src is a folder; add recursive=1"&@set ".bp.rc=2"&@goto :eof)
@set ".bp.px=%.bp.ap%"
  @if "%.bp.px:~-1%" == "*" (@set ".bp.px=%.bp.px:~0,-1%")
  @if NOT defined .bp.px (@goto bp.apply.walk)
  @if NOT "%.bp.px:~-1%" == "/" (@set ".bp.px=%.bp.px%/")
  @if "%.bp.px%" == "/" (@set ".bp.px=")
  :bp.apply.walk
@set ".bp.sd=%.bp.sf%"
  @if "%.bp.sd:~-1%" == "\" (@set ".bp.sd=%.bp.sd:~0,-1%")
@for /r "%.bp.sd%" %%F in (*) do @if NOT defined .bp.err @set ".bp.sf=%%~fF"&@call :bp.add.dirfile
@goto :eof
  :bp.apply.props
@call :bp.find "%.bp.ap%" "%.bp.tt%"
  @if NOT defined .bp.fi (@set ".bp.err=[%.bp.sec%]: no such entry, and no src to add it from"&@set ".bp.rc=1"&@goto :eof)
@set ".bp.one=%.bp.fi%"
@call :bp.set.one %.bp.fi%
@set ".bp.claim[%.bp.one%]=1"
@goto :eof
  :bp.apply.key
@call :bp.get .bp.m[%1].%2
  @if defined .bp.t (@set ".bp.o.%3=%.bp.t%")
@goto :eof
  :bp.apply.x
@call :bp.get .bp.m[%1].x[%2]
@set ".bp.o.x[%2]=%.bp.t%"
@goto :eof

@rem bp.iniRead(): void in env:.bp.mn .bp.mi.* .bp.m[k].* .bp.mx.k
@rem   readManifestTopKeysAndSections(fileIn.bp.ini)
:bp.ini.read
@set ".bp.mn=0"
@for /f "usebackq eol=; delims=" %%L in ("%.bp.ini%") do @set ".bp.l=%%L"&@call :bp.ini.line
@goto :eof
  :bp.ini.line
  @if "%.bp.l:~0,1%" == "#" (@goto :eof)
  @if "%.bp.l:~0,1%" == "[" (@goto bp.ini.sec)
@set ".bp.ik="&@set ".bp.iv="
@for /f "tokens=1* delims==" %%A in ("%.bp.l%") do @set ".bp.ik=%%A"&@set ".bp.iv=%%B"
  @if NOT defined .bp.ik (@goto :eof)
  @if "%.bp.mn%" == "0" (@set ".bp.mi.%.bp.ik%=%.bp.iv%"&@goto :eof)
  @if /i NOT "%.bp.ik%" == "exclude" (@goto bp.ini.kv)
@set /a ".bp.mx.%.bp.mn%+=1"
@call set ".bp.ik=x[%%.bp.mx.%.bp.mn%%%]"
  :bp.ini.kv
@set ".bp.m[%.bp.mn%].%.bp.ik%=%.bp.iv%"
@goto :eof
  :bp.ini.sec
@set /a ".bp.mn+=1"
@set ".bp.l=%.bp.l:~1%"
@set ".bp.m[%.bp.mn%].addr=%.bp.l:]=%"
@goto :eof

@rem bp.fresh(): void in env:.bp.err .bp.rc .bp.name .bp.def .bp.next .bp.en
@rem   startEmptyPackInMemory()
:bp.fresh
  @if exist "%.bp.pk%" @if NOT defined .bp.force (@set ".bp.err=%.bp.pk% exists; use -f to overwrite it"&@set ".bp.rc=4"&@goto :eof)
@for %%P in ("%.bp.pk%") do @set ".bp.name=%%~nP"
  @if defined .bp.o.n (@set ".bp.name=%.bp.o.n%")
@call :bp.name.check "%.bp.name%" name
  @if defined .bp.err (@goto :eof)
@set ".bp.def="&@set ".bp.next=1"&@set ".bp.en=0"
  @if NOT defined .bp.o.t (@goto :eof)
@call :bp.name.check "%.bp.o.t%" tag
  @if defined .bp.err (@goto :eof)
@set ".bp.def=%.bp.o.t%"&@set ".bp.tg.%.bp.o.t%=1"
@goto :eof

@rem bp.load(): void in env:.bp.err .bp.rc .bp.name .bp.def .bp.next .bp.en .bp.e[] .bp.b.* .bp.tg.*
@rem   readIndexOfPack(packIn.bp.pk)
:bp.load
@set ".bp.en=0"
  @if NOT exist "%.bp.pk%" (@set ".bp.err=%.bp.pk%: no such pack"&@set ".bp.rc=1"&@goto :eof)
@for /f "tokens=2-4 delims=|" %%A in ('@"%SystemRoot%\System32\findstr.exe" /b /c:"@rem bp/1|" "%.bp.pk%"') do @set ".bp.h.%%A"&@set ".bp.h.%%B"&@set ".bp.h.%%C"
  @if NOT defined .bp.h.name (@set ".bp.err=%.bp.pk% is not a batpak pack"&@set ".bp.rc=3"&@goto :eof)
@set ".bp.name=%.bp.h.name%"&@set ".bp.def=%.bp.h.default%"&@set ".bp.next=%.bp.h.next%"
  @if "%.bp.def%" == "-" (@set ".bp.def=")
@for /f "tokens=2 delims=|" %%A in ('@"%SystemRoot%\System32\findstr.exe" /b /c:"@rem bpt|" "%.bp.pk%"') do @set ".bp.tg.%%A=1"
@for /f "tokens=1* delims=|" %%A in ('@"%SystemRoot%\System32\findstr.exe" /b /c:"@rem bpe|" "%.bp.pk%"') do @set ".bp.l=%%B"&@call :bp.load.e
@for /f "tokens=2* delims=|" %%A in ('@"%SystemRoot%\System32\findstr.exe" /b /c:"@rem bpb|" "%.bp.pk%"') do @set ".bp.b.%%A=%%B"
@set ".bp.l="
@goto :eof
  :bp.load.e
@set /a ".bp.en+=1"
@set ".bp.e[%.bp.en%]=%.bp.l%"
@goto :eof

@rem bp.save(): void in env:.bp.err .bp.rc
@rem   writeStubIndexAndUsedBlocksThenReplacePack(packIn.bp.pk)
:bp.save
@set ".bp.new=%.bp.pk%.%RANDOM%.new"
@call :bp.stub >"%.bp.new%"
  @if errorlevel 1 (@set ".bp.err=cannot write %.bp.new%"&@set ".bp.rc=3"&@goto :eof)
@set ".bp.hd=%.bp.def%"
  @if NOT defined .bp.hd (@set ".bp.hd=-")
@set ".bp.l=name=%.bp.name%|default=%.bp.hd%|next=%.bp.next%"
@>>"%.bp.new%" (@setlocal EnableDelayedExpansion&@echo(!.bp.q.h!!.bp.l!&@endlocal)
@for /f "delims==" %%T in ('@set .bp.tg. 2^>NUL') do @set ".bp.x=%%T"&@call :bp.save.t
@for /f "delims==" %%V in ('@set .bp.u. 2^>NUL') do @set "%%V="
@for /l %%I in (1,1,%.bp.en%) do @call :bp.save.e %%I
@for /f "tokens=1* delims==" %%A in ('@set .bp.b. 2^>NUL') do @set ".bp.x=%%A"&@set ".bp.y=%%B"&@call :bp.save.b
@for /f "delims==" %%A in ('@set .bp.b. 2^>NUL') do @set ".bp.x=%%A"&@call :bp.save.d
  @if defined .bp.err (@del "%.bp.new%" >NUL 2>NUL&@goto :eof)
@move /y "%.bp.new%" "%.bp.pk%" >NUL
  @if errorlevel 1 (@del "%.bp.new%" >NUL 2>NUL&@set ".bp.err=cannot replace %.bp.pk%; is it running?"&@set ".bp.rc=4")
@goto :eof
  :bp.save.t
@set ".bp.l=%.bp.x:~7%"
@>>"%.bp.new%" (@setlocal EnableDelayedExpansion&@echo(!.bp.q.t!!.bp.l!&@endlocal)
@goto :eof
  :bp.save.e
@call :bp.get .bp.e[%1]
  @if NOT defined .bp.t (@goto :eof)
@for /f "tokens=3 delims=|" %%B in ("%.bp.t%") do @set ".bp.u.%%B=1"
@>>"%.bp.new%" (@setlocal EnableDelayedExpansion&@echo(!.bp.q.e!!.bp.t!&@endlocal)
@goto :eof
  :bp.save.b
@set ".bp.id=%.bp.x:~6%"
  @if NOT defined .bp.u.%.bp.id% (@goto :eof)
@set ".bp.l=%.bp.id%|%.bp.y%"
@>>"%.bp.new%" (@setlocal EnableDelayedExpansion&@echo(!.bp.q.b!!.bp.l!&@endlocal)
@goto :eof
  :bp.save.d
@set ".bp.id=%.bp.x:~6%"
  @if NOT defined .bp.u.%.bp.id% (@goto :eof)
@call :bp.get .bp.bf.%.bp.id%
  @if defined .bp.t (@type "%.bp.t%" >>"%.bp.new%"&@goto :eof)
@call :bp.code %.bp.id%
@"%SystemRoot%\System32\findstr.exe" /b /c:"%.bp.c%" "%.bp.pk%" >>"%.bp.new%"
@goto :eof

@rem bp.stub(): void
@rem   printStubLinesOfThisFile(fileIn.bp.self)
:bp.stub
@set ".bp.s0="&@set ".bp.s1="
@for /f "delims=:" %%N in ('@"%SystemRoot%\System32\findstr.exe" /n /b /c:"@rem batpak-stub-begin" "%.bp.self%"') do @set ".bp.s0=%%N"
@for /f "delims=:" %%N in ('@"%SystemRoot%\System32\findstr.exe" /n /b /c:"@rem batpak-stub-end" "%.bp.self%"') do @set ".bp.s1=%%N"
  @if NOT defined .bp.s0 (@exit /b 1)
  @if NOT defined .bp.s1 (@exit /b 1)
@for /f "skip=%.bp.s0% delims=" %%L in ('@"%SystemRoot%\System32\findstr.exe" /n "^" "%.bp.self%"') do @set ".bp.l=%%L"&@setlocal EnableDelayedExpansion&@for /f "delims=:" %%N in ("!.bp.l!") do @(if %%N LSS %.bp.s1% echo(!.bp.l:*:=!)&@endlocal
@exit /b 0

@rem bp.addAll(): void in env:.bp.err .bp.rc
@rem   addEverySourceFromArgumentThree()
:bp.add.all
@set ".bp.tt=%.bp.o.t%"
  @if NOT defined .bp.tt (@set ".bp.tt=%.bp.def%")
  @if NOT defined .bp.tt (@set ".bp.err=no tag: give -t TAG, or make a default tag first"&@set ".bp.rc=2"&@goto :eof)
@call :bp.name.check "%.bp.tt%" tag
  @if defined .bp.err (@goto :eof)
  @if %argc% LSS 3 (@set ".bp.err=%.bp.cmd%: missing SRC"&@set ".bp.rc=2"&@goto :eof)
  @if defined .bp.o.src (@set ".bp.err=--src and --no-src are for set; use -S"&@set ".bp.rc=2"&@goto :eof)
@call :bp.opts.check
  @if defined .bp.err (@goto :eof)
  @if defined .bp.o.m (@set ".bp.m0=%.bp.o.m%")
@set ".bp.px="
  @if NOT defined .bp.o.p (@goto bp.add.all.go)
@set ".bp.px=%.bp.o.p:\=/%/"
  @if "%.bp.px:~-2%" == "//" (@set ".bp.px=%.bp.px:~0,-1%")
  :bp.add.all.go
@set ".bp.added=0"
@for /l %%I in (3,1,%argc%) do @if NOT defined .bp.err @call :bp.add.src %%I
  @if defined .bp.err (@goto :eof)
  @if "%.bp.o.e%" == "entry" @if %.bp.added% GTR 1 (@set ".bp.err=-e marks one entry, but %.bp.added% files were added"&@set ".bp.rc=2"&@goto :eof)
@set ".bp.tg.%.bp.tt%=1"
  @if NOT defined .bp.def (@set ".bp.def=%.bp.tt%")
@goto :eof

@rem bp.addSrc(n): void in env:.bp.err .bp.rc
@rem   addFileOrFolderOfArgument(argumentIndex)
:bp.add.src
@call :bp.argv %1
@for %%F in ("%.bp.a%") do @set ".bp.sf=%%~fF"&@set ".bp.sn=%%~nxF"&@set ".bp.sa=%%~aF"
  @if NOT exist "%.bp.sf%" (@set ".bp.err=%.bp.a%: no such file"&@set ".bp.rc=1"&@goto :eof)
  @if /i "%.bp.sa:~0,1%" == "d" (@goto bp.add.dir)
@set ".bp.rel=%.bp.sn%"
@goto bp.add.file
  :bp.add.dir
  @if NOT defined .bp.rec (@set ".bp.err=%.bp.a% is a folder; use -r"&@set ".bp.rc=2"&@goto :eof)
@set ".bp.sd=%.bp.sf%"
  @if "%.bp.sd:~-1%" == "\" (@set ".bp.sd=%.bp.sd:~0,-1%")
@for /r "%.bp.sd%" %%F in (*) do @if NOT defined .bp.err @set ".bp.sf=%%~fF"&@call :bp.add.dirfile
@goto :eof
  :bp.add.dirfile
@call set ".bp.rel=%%.bp.sf:%.bp.sd%\=%%"
@set ".bp.rel=%.bp.rel:\=/%"
@set ".bp.gs=%.bp.rel%"
@for /l %%X in (1,1,%.bp.xn%) do @if defined .bp.o.x[%%X] @call :bp.add.skip %%X
  @if defined .bp.skip (@set ".bp.skip="&@goto :eof)
@goto bp.add.file
  :bp.add.skip
  @if defined .bp.skip (@goto :eof)
@call :bp.get .bp.o.x[%1]
@set ".bp.gp=%.bp.t:\=/%"
@call :bp.glob
  @if defined .bp.gm (@set ".bp.skip=1")
@goto :eof

@rem bp.addFile(): void in env:.bp.err .bp.rc
@rem   addOneFileAsEntry(fileIn.bp.sf, relativePathIn.bp.rel)
:bp.add.file
@set ".bp.ep=%.bp.px%%.bp.rel%"
@set ".bp.mm=%.bp.m0%"
  @if NOT defined .bp.mm (@set ".bp.mm=cab"&@for %%F in ("%.bp.sf%") do @for %%X in (.vbs .js .wsf .ps1 .cmd .bat .txt .ini .md .inf .reg .csv .json .xml) do @if /i "%%~xF" == "%%X" @set ".bp.mm=text")
@call :bp.find "%.bp.ep%" "%.bp.tt%"
  @if defined .bp.fi @if NOT defined .bp.yes (@set ".bp.err=%.bp.ep%@%.bp.tt% exists; use -y to replace it, or update"&@set ".bp.rc=4"&@goto :eof)
@call :bp.blk.make "%.bp.sf%" %.bp.mm%
  @if defined .bp.err (@goto :eof)
  @if "%.bp.o.e%" == "entry" (@call :bp.entry.clear "%.bp.tt%")
@set ".bp.f.path=%.bp.ep%"&@set ".bp.f.tag=%.bp.tt%"&@set ".bp.f.blk=%.bp.nb%"
@set ".bp.f.dest={cache}"&@set ".bp.f.as={path}"&@set ".bp.f.run=auto"&@set ".bp.f.ent=-"&@set ".bp.f.chk=size"&@set ".bp.f.src=-"
  @if defined .bp.o.d (@set ".bp.f.dest=%.bp.o.d%")
  @if defined .bp.o.a (@set ".bp.f.as=%.bp.o.a%")
  @if defined .bp.o.run (@set ".bp.f.run=%.bp.o.run%")
  @if defined .bp.o.c (@set ".bp.f.chk=%.bp.o.c%")
  @if "%.bp.o.e%" == "entry" (@set ".bp.f.ent=entry")
  @if defined .bp.savesrc (@call :bp.src.of "%.bp.sf%")
  @if defined .bp.savesrc (@set ".bp.f.src=%.bp.so%")
  @if NOT defined .bp.fi (@set /a ".bp.en+=1")
  @if NOT defined .bp.fi (@set ".bp.fi=%.bp.en%")
@call :bp.eput %.bp.fi%
@set ".bp.claim[%.bp.fi%]=1"
@set /a ".bp.added+=1"
  @if NOT defined .bp.quiet (@for /f "delims=" %%L in ("added %.bp.ep%@%.bp.tt%") do @echo(%%L)
@goto :eof

@rem bp.srcOf(file): S in env:.bp.so
@rem   pathRelativeToPackFolderElseAbsolute(file)
:bp.src.of
@set ".bp.so=%~f1"
@call set ".bp.t=%%.bp.so:%.bp.pd%\=%%"
  @if NOT "%.bp.t%" == "%.bp.so%" (@set ".bp.so=%.bp.t%")
@set ".bp.so=%.bp.so:\=/%"
@goto :eof

@rem bp.optsCheck(): void in env:.bp.err .bp.rc
@rem   rejectUnknownMethodRunOrCheck()
:bp.opts.check
  @if defined .bp.o.m (@set ".bp.k=")
  @if defined .bp.o.m (@for %%M in (raw text cab) do @if /i "%.bp.o.m%" == "%%M" @set ".bp.k=%%M")
  @if defined .bp.o.m @if NOT defined .bp.k (@set ".bp.err=unknown method '%.bp.o.m%'; use raw, text or cab"&@set ".bp.rc=2"&@goto :eof)
  @if defined .bp.o.m (@set ".bp.o.m=%.bp.k%")
  @if defined .bp.o.run (@set ".bp.k=")
  @if defined .bp.o.run (@for %%M in (auto exe cscript wscript pwsh none) do @if /i "%.bp.o.run%" == "%%M" @set ".bp.k=%%M")
  @if defined .bp.o.run @if NOT defined .bp.k (@set ".bp.err=unknown --run '%.bp.o.run%'; use auto, exe, cscript, wscript, pwsh or none"&@set ".bp.rc=2"&@goto :eof)
  @if defined .bp.o.run (@set ".bp.o.run=%.bp.k%")
  @if defined .bp.o.c (@set ".bp.k=")
  @if defined .bp.o.c (@for %%M in (size hash) do @if /i "%.bp.o.c%" == "%%M" @set ".bp.k=%%M")
  @if defined .bp.o.c @if NOT defined .bp.k (@set ".bp.err=unknown check '%.bp.o.c%'; use size or hash"&@set ".bp.rc=2"&@goto :eof)
  @if defined .bp.o.c (@set ".bp.o.c=%.bp.k%")
  @if defined .bp.o.src (@set ".bp.o.src=%.bp.o.src:\=/%")
@goto :eof

@rem bp.entryClear(tag): void
@rem   clearEntryFlagOfEveryEntryInTag(tag)
:bp.entry.clear
@set ".bp.ct=%~1"
@for /l %%I in (1,1,%.bp.en%) do @call :bp.entry.clear.one %%I
@goto :eof
  :bp.entry.clear.one
@call :bp.eget %1
  @if NOT defined .bp.f.path (@goto :eof)
  @if /i NOT "%.bp.f.tag%" == "%.bp.ct%" (@goto :eof)
  @if NOT "%.bp.f.ent%" == "entry" (@goto :eof)
@set ".bp.f.ent=-"
@call :bp.eput %1
@goto :eof

@rem bp.select(n): void in env:.bp.sel[] .bp.err .bp.rc
@rem   markEntriesMatchingArgumentsFrom(argumentIndex)
:bp.select
@for /f "delims==" %%V in ('@set .bp.sel[ 2^>NUL') do @set "%%V="
@set ".bp.sn=0"
  @if %argc% LSS %1 (@goto bp.select.all)
@for /l %%A in (%1,1,%argc%) do @if NOT defined .bp.err @call :bp.select.arg %%A
@goto :eof
  :bp.select.all
@set ".bp.st=%.bp.def%"
  @if NOT defined .bp.all @if NOT defined .bp.st (@set ".bp.err=the pack has no default tag; name entries as PATH@TAG"&@set ".bp.rc=1"&@goto :eof)
@set ".bp.gp=*"&@set ".bp.sall=%.bp.all%"
@for /l %%I in (1,1,%.bp.en%) do @call :bp.select.try %%I
@goto :eof
  :bp.select.arg
@call :bp.argv %1
@call :bp.addr "%.bp.a%"
@set ".bp.st=%.bp.at%"
  @if NOT defined .bp.st (@set ".bp.st=%.bp.def%")
  @if NOT defined .bp.st @if NOT defined .bp.all (@set ".bp.err=%.bp.a%: the pack has no default tag; name it as PATH@TAG"&@set ".bp.rc=1"&@goto :eof)
  @if defined .bp.at (@set ".bp.sall=")
  @if NOT defined .bp.at (@set ".bp.sall=%.bp.all%")
@set ".bp.gp=%.bp.ap%"&@set ".bp.sn0=%.bp.sn%"
@for /l %%I in (1,1,%.bp.en%) do @call :bp.select.try %%I
  @if "%.bp.sn%" == "%.bp.sn0%" (@set ".bp.err=%.bp.a% matches no entry"&@set ".bp.rc=1")
@goto :eof
  :bp.select.try
@call :bp.eget %1
  @if NOT defined .bp.f.path (@goto :eof)
  @if NOT defined .bp.sall @if /i NOT "%.bp.f.tag%" == "%.bp.st%" (@goto :eof)
@set ".bp.gs=%.bp.f.path%"
@call :bp.glob
  @if NOT defined .bp.gm (@goto :eof)
  @if NOT defined .bp.sel[%1] (@set /a ".bp.sn+=1")
@set ".bp.sel[%1]=1"
@goto :eof

@rem bp.selectOne(n): S in env:.bp.one .bp.err .bp.rc
@rem   findTheOneEntryOfArgument(argumentIndex)
:bp.select.one
@set ".bp.one="
  @if %argc% LSS %1 (@set ".bp.err=%.bp.cmd%: missing ENTRY"&@set ".bp.rc=2"&@goto :eof)
@set ".bp.argc0=%argc%"&@set "argc=%1"
@call :bp.select %1
@set "argc=%.bp.argc0%"
  @if defined .bp.err (@goto :eof)
  @if NOT "%.bp.sn%" == "1" (@call :bp.argv %1)
  @if NOT "%.bp.sn%" == "1" (@set ".bp.err=%.bp.a% matches %.bp.sn% entries; %.bp.cmd% takes one"&@set ".bp.rc=2"&@goto :eof)
@for /l %%I in (1,1,%.bp.en%) do @if defined .bp.sel[%%I] @set ".bp.one=%%I"
@goto :eof

@rem bp.addr(address): S in env:.bp.ap .bp.at
@rem   splitPathAndTag(address)
:bp.addr
@set ".bp.ap=%~1"&@set ".bp.at="
  @if "%~1" == "" (@goto :eof)
@for /f "tokens=1,2 delims=@" %%A in ("%~1") do @set ".bp.ap=%%A"&@set ".bp.at=%%B"
@set ".bp.ap=%.bp.ap:\=/%"
@goto :eof

@rem bp.find(path, tag): S in env:.bp.fi
@rem   indexOfEntryWithPathAndTag(path, tag)
:bp.find
@set ".bp.fi="&@set ".bp.fp=%~1"&@set ".bp.ft=%~2"
@for /l %%I in (1,1,%.bp.en%) do @call :bp.find.one %%I
@goto :eof
  :bp.find.one
  @if defined .bp.fi (@goto :eof)
@call :bp.eget %1
  @if NOT defined .bp.f.path (@goto :eof)
  @if /i "%.bp.f.path%" == "%.bp.fp%" @if /i "%.bp.f.tag%" == "%.bp.ft%" (@set ".bp.fi=%1")
@goto :eof

@rem bp.eget(i): void in env:.bp.f.*
@rem   splitEntryRecordIntoFields(entryIndex)
:bp.eget
@set ".bp.f.path="&@set ".bp.f.tag="&@set ".bp.f.ent="
@call :bp.get .bp.e[%1]
  @if NOT defined .bp.t (@goto :eof)
@for /f "tokens=1-9 delims=|" %%A in ("%.bp.t%") do @set ".bp.f.path=%%A"&@set ".bp.f.tag=%%B"&@set ".bp.f.blk=%%C"&@set ".bp.f.dest=%%D"&@set ".bp.f.as=%%E"&@set ".bp.f.run=%%F"&@set ".bp.f.ent=%%G"&@set ".bp.f.chk=%%H"&@set ".bp.f.src=%%I"
@goto :eof

@rem bp.eput(i): void in env:.bp.e[i]
@rem   joinFieldsIntoEntryRecord(entryIndex)
:bp.eput
@set ".bp.e[%1]=%.bp.f.path%|%.bp.f.tag%|%.bp.f.blk%|%.bp.f.dest%|%.bp.f.as%|%.bp.f.run%|%.bp.f.ent%|%.bp.f.chk%|%.bp.f.src%"
@goto :eof

@rem bp.get(name): S in env:.bp.t
@rem   copyVariableWithoutExpandingItsText(variableName)
:bp.get
@setlocal EnableDelayedExpansion
@for /f "delims=" %%A in ("=!%~1!") do @endlocal&@set ".bp.t=%%A"
@set ".bp.t=%.bp.t:~1%"
@goto :eof

@rem bp.argv(n): S in env:.bp.a
@rem   positionalArgument(index)
:bp.argv
@set ".bp.a="
@for /f "tokens=1* delims==" %%A in ('@set argv[%1] 2^>NUL') do @if "%%A" == "argv[%1]" @set ".bp.a=%%B"
@goto :eof

@rem bp.extra(n): void in env:.bp.err .bp.rc
@rem   rejectExtraOperand(argumentIndex)
:bp.extra
@call :bp.argv %1
@set ".bp.err=extra operand '%.bp.a%'"&@set ".bp.rc=2"
@goto :eof

@rem bp.nameCheck(value, what): void in env:.bp.err .bp.rc
@rem   rejectNameWithCharactersOutsideSafeSet(value, kind)
:bp.name.check
  @if "%~1" == "" (@set ".bp.err=empty %~2"&@set ".bp.rc=2"&@goto :eof)
@>"%.bp.tmp%\name.txt" echo(%~1
@"%SystemRoot%\System32\findstr.exe" /r /c:"[^0-9a-zA-Z._+-]" "%.bp.tmp%\name.txt" >NUL
  @if NOT errorlevel 1 (@set ".bp.err=%~2 '%~1' may hold only letters, digits and . _ + -"&@set ".bp.rc=2")
@goto :eof

@rem bp.glob(): B in env:.bp.gm
@rem   matchPathAgainstWildcard(patternIn.bp.gp, pathIn.bp.gs)
:bp.glob
@set ".bp.gm="
@setlocal EnableDelayedExpansion
@set "p=!.bp.gp!"&@set "r="&@set "w="
@for /l %%I in (0,1,259) do @if NOT "!p:~%%I,1!" == "" @set "c=!p:~%%I,1!"&@(if "!c!" == "*" (set "r=!r!.*"&set "w=1") else if "!c!" == "?" (set "r=!r!."&set "w=1") else if "!c!" == "." (set "r=!r!\.") else if "!c!" == "[" (set "r=!r!\[") else if "!c!" == "]" (set "r=!r!\]") else if "!c!" == "$" (set "r=!r!\$") else set "r=!r!!c!")
  @if NOT defined w @if /i "!p!" == "!.bp.gs!" (@endlocal&@set ".bp.gm=1"&@goto :eof)
  @if NOT defined w (@endlocal&@goto :eof)
@>"%.bp.tmp%\glob.txt" echo(!.bp.gs!
@"%SystemRoot%\System32\findstr.exe" /r /i /x /c:"!r!" "%.bp.tmp%\glob.txt" >NUL
@endlocal&@if NOT errorlevel 1 @set ".bp.gm=1"
@goto :eof

@rem bp.code(id): S in env:.bp.c
@rem   whitespacePrefixOfBlock(blockId)
:bp.code
@setlocal EnableDelayedExpansion
@set "c="
@for /l %%I in (11,-1,0) do @(set /a "x=(%1>>%%I)&1" >NUL&if !x! == 1 (set "c=!c!	") else (set "c=!c! "))
@endlocal&@set ".bp.c=%c%"
@goto :eof

@rem bp.hash(file): S in env:.bp.hv
@rem   sha256OfFile(file)
:bp.hash
@set ".bp.hv="
  @if "%~z1" == "0" (@set ".bp.hv=%.bp.empty%"&@goto :eof)
@for /f "skip=1 delims=" %%H in ('@"%SystemRoot%\System32\certutil.exe" -hashfile "%~1" SHA256 2^>NUL') do @if NOT defined .bp.hv @set ".bp.hv=%%H"
  @if defined .bp.hv (@set ".bp.hv=%.bp.hv: =%")
@goto :eof

@rem bp.blkMake(file, method): S in env:.bp.nb .bp.err .bp.rc
@rem   encodeFileIntoNewBlockOrReuseEqualOne(file, method)
:bp.blk.make
@set ".bp.src=%~f1"&@set ".bp.mm=%~2"&@set ".bp.nb="
  @if %.bp.next% GTR 4095 (@set ".bp.err=the pack has used all 4095 block numbers"&@set ".bp.rc=3"&@goto :eof)
@set ".bp.id=%.bp.next%"
@call :bp.code %.bp.id%
@set ".bp.dat=%.bp.tmp%\b%.bp.id%.dat"
@for %%F in ("%.bp.src%") do @set ".bp.sz=%%~zF"
  @if "%.bp.sz%" == "0" (@set ".bp.sh=%.bp.empty%"&@type NUL >"%.bp.dat%"&@goto bp.blk.make.done)
  @if /i "%.bp.mm%" == "text" (@goto bp.blk.make.text)
@call :bp.hash "%.bp.src%"
@set ".bp.sh=%.bp.hv%"
@call :bp.blk.find
  @if defined .bp.nb (@goto :eof)
@set ".bp.in=%.bp.src%"
  @if /i NOT "%.bp.mm%" == "cab" (@goto bp.blk.make.enc)
@del "%.bp.tmp%\b.cab" >NUL 2>NUL
@"%SystemRoot%\System32\makecab.exe" /D CompressionType=LZX /D CompressionMemory=21 "%.bp.src%" "%.bp.tmp%\b.cab" >NUL
  @if NOT exist "%.bp.tmp%\b.cab" (@set ".bp.err=makecab could not pack %.bp.src%"&@set ".bp.rc=3"&@goto :eof)
@set ".bp.in=%.bp.tmp%\b.cab"
  :bp.blk.make.enc
@"%SystemRoot%\System32\certutil.exe" -f -encode "%.bp.in%" "%.bp.tmp%\b.b64" >NUL
  @if errorlevel 1 (@set ".bp.err=certutil could not encode %.bp.src%"&@set ".bp.rc=3"&@goto :eof)
@"%SystemRoot%\System32\findstr.exe" /v /c:"-----" "%.bp.tmp%\b.b64" >"%.bp.tmp%\b.lines"
@>"%.bp.dat%" (@for /f "usebackq delims=" %%L in ("%.bp.tmp%\b.lines") do @echo(%.bp.c%%%L)
@goto bp.blk.make.done
  :bp.blk.make.text
@"%SystemRoot%\System32\findstr.exe" /n "^" "%.bp.src%" >"%.bp.tmp%\b.lines"
@>"%.bp.dat%" (@for /f "usebackq delims=" %%L in ("%.bp.tmp%\b.lines") do @set ".bp.l=%%L"&@setlocal EnableDelayedExpansion&@echo(!.bp.c!!.bp.l:*:=!&@endlocal)
@>"%.bp.tmp%\t.out" (@for /f "usebackq delims=" %%L in ("%.bp.dat%") do @set ".bp.l=%%L"&@setlocal EnableDelayedExpansion&@echo(!.bp.l:~12!&@endlocal)
@for %%F in ("%.bp.tmp%\t.out") do @set ".bp.sz=%%~zF"
@call :bp.hash "%.bp.tmp%\t.out"
@set ".bp.sh=%.bp.hv%"
@call :bp.blk.find
  @if defined .bp.nb (@del "%.bp.dat%" >NUL 2>NUL&@goto :eof)
  :bp.blk.make.done
@call :bp.blk.find
  @if defined .bp.nb (@del "%.bp.dat%" >NUL 2>NUL&@goto :eof)
@set ".bp.b.%.bp.id%=%.bp.mm%|%.bp.sh%|%.bp.sz%"&@set ".bp.bf.%.bp.id%=%.bp.dat%"&@set ".bp.nb=%.bp.id%"
@set /a ".bp.next+=1"
@goto :eof
  :bp.blk.find
@set ".bp.want=%.bp.mm%|%.bp.sh%|%.bp.sz%"&@set ".bp.x="
@for /f "tokens=1* delims==" %%A in ('@set .bp.b. 2^>NUL') do @if /i "%%B" == "%.bp.want%" @set ".bp.x=%%A"
  @if defined .bp.x (@set ".bp.nb=%.bp.x:~6%")
@goto :eof

@rem bp.blkOut(id, file): void in env:.bp.err .bp.rc
@rem   decodeBlockIntoFileAndCheckHash(blockId, outputFile)
:bp.blk.out
@set ".bp.oid=%1"&@set ".bp.of=%~f2"
@call :bp.get .bp.b.%1
  @if NOT defined .bp.t (@set ".bp.err=block %1 is missing from the index"&@set ".bp.rc=3"&@goto :eof)
@for /f "tokens=1-3 delims=|" %%A in ("%.bp.t%") do @set ".bp.om=%%A"&@set ".bp.oh=%%B"&@set ".bp.oz=%%C"
@del "%.bp.of%" >NUL 2>NUL
  @if "%.bp.oz%" == "0" (@type NUL >"%.bp.of%"&@goto bp.blk.out.chk)
@call :bp.code %1
@call :bp.get .bp.bf.%1
@set ".bp.from=%.bp.t%"
  @if NOT defined .bp.from (@set ".bp.from=%.bp.pk%")
@"%SystemRoot%\System32\findstr.exe" /b /c:"%.bp.c%" "%.bp.from%" >"%.bp.tmp%\o.in"
  @if /i "%.bp.om%" == "text" (@goto bp.blk.out.text)
@del "%.bp.tmp%\o.dec" >NUL 2>NUL
@"%SystemRoot%\System32\certutil.exe" -f -decode "%.bp.tmp%\o.in" "%.bp.tmp%\o.dec" >NUL 2>NUL
  @if /i "%.bp.om%" == "cab" (@"%SystemRoot%\System32\expand.exe" "%.bp.tmp%\o.dec" "%.bp.of%" >NUL 2>NUL) else (@move /y "%.bp.tmp%\o.dec" "%.bp.of%" >NUL 2>NUL)
@goto bp.blk.out.chk
  :bp.blk.out.text
@>"%.bp.of%" (@for /f "usebackq delims=" %%L in ("%.bp.tmp%\o.in") do @set ".bp.l=%%L"&@setlocal EnableDelayedExpansion&@echo(!.bp.l:~12!&@endlocal)
  :bp.blk.out.chk
  @if NOT exist "%.bp.of%" (@set ".bp.err=block %1 could not be decoded"&@set ".bp.rc=3"&@goto :eof)
@call :bp.hash "%.bp.of%"
  @if /i NOT "%.bp.hv%" == "%.bp.oh%" (@set ".bp.err=block %1 does not match its sha256"&@set ".bp.rc=3")
@goto :eof

@rem bp.tmpNew(): S in env:.bp.tmp
@rem   makeWorkFolder()
:bp.tmp.new
@set ".bp.tmp=%TEMP%\batpak.%RANDOM%%RANDOM%"
  @if exist "%.bp.tmp%" (@goto bp.tmp.new)
@md "%.bp.tmp%" >NUL 2>NUL
@goto :eof

@rem bp.clean(): void
@rem   removeCommandVariables()
:bp.clean
@for /f "delims==" %%V in ('@set .bp. 2^>NUL') do @set "%%V="
@for %%P in (argv[ argk[) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="
@goto :eof

@rem The lines from here to batpak-stub-end are copied to the top of every pack.
@rem batpak-stub-begin
@rem This file is a batpak pack: run it, or run it with --batpak-info.
@setlocal EnableExtensions DisableDelayedExpansion
@set "bps.me=%~f0"&@set "bps.do=run"&@set "bps.sel="&@set "bps.dd="&@set "bps.err="&@set "bps.rc=0"&@set "bps.run="
  @rem Called by a path without its extension, %~f0 has none either.
  @if NOT exist "%bps.me%" (@for %%E in (.bat .cmd) do @if exist "%~f0%%E" @set "bps.me=%~f0%%E")
  @if /i "%~1" == "--batpak-where" (@set "bps.do=where"&@goto :bps.opt2)
  @if /i "%~1" == "--batpak-extract" (@set "bps.do=extract"&@goto :bps.opt2)
  @if /i "%~1" == "--batpak-verify" (@set "bps.do=verify")
  @if /i "%~1" == "--batpak-gc" (@set "bps.do=gc")
  @if /i "%~1" == "--batpak-info" (@set "bps.do=info")
@goto :bps.opts
  :bps.opt2
  @rem The second and third arguments are read only here, so payload arguments with quotes never reach a parsed line.
  @if "%bps.do%" == "where" (@set "bps.sel=%~2")
  @if "%bps.do%" == "extract" @if /i "%~2" == "-d" (@set "bps.dd=%~f3")
  :bps.opts
  @if defined BATPAK (@set "bps.do=%BATPAK%")
@call :bps.load
  @if NOT defined bps.err @if /i "%bps.do%" == "info" (@call :bps.info&@exit /b 0)
  @if NOT defined bps.err @if /i "%bps.do%" == "gc" (@call :bps.gc&@exit /b 0)
  @if NOT defined bps.err (@call :bps.walk)
  @if defined bps.err (@for /f "delims=" %%E in ("%bps.err%") do @echo(%~n0: %%E>&2)
  @if defined bps.err (@exit /b %bps.rc%)
  @if /i NOT "%bps.do%" == "run" (@exit /b %bps.rc%)
  @if NOT defined bps.run (@exit /b 0)
@endlocal&%bps.run% %*
@exit /b %ERRORLEVEL%
  :bps.load
@for %%D in ("%~dp0.") do @set "bps.here=%%~fD"
@set "bps.name="&@set "bps.default="
@for /f "tokens=2,3 delims=|" %%A in ('@"%SystemRoot%\System32\findstr.exe" /b /c:"@rem bp/1|" "%bps.me%"') do @set "bps.%%A"&@set "bps.%%B"
  @if NOT defined bps.name (@set "bps.err=this file has no batpak index"&@set "bps.rc=3"&@goto :eof)
@set "bps.tag=%bps.default%"
  @if "%bps.tag%" == "-" (@set "bps.tag=")
  @if /i "%bps.do%" == "info" (@goto :eof)
  @if /i "%bps.do%" == "gc" (@goto :eof)
  @if NOT defined bps.tag (@set "bps.err=the pack has no default tag; set one with: batpak tag PACK default TAG"&@set "bps.rc=4"&@goto :eof)
@for /f "tokens=2-5 delims=|" %%A in ('@"%SystemRoot%\System32\findstr.exe" /b /c:"@rem bpb|" "%bps.me%"') do @set "bps.bm.%%A=%%B"&@set "bps.bh.%%A=%%C"&@set "bps.bz.%%A=%%D"
@set "bps.cache=%LOCALAPPDATA%\batpak\%bps.name%\%bps.tag%"&@set "bps.tmp=%TEMP%\batpak\%bps.name%\%bps.tag%"
@goto :eof
  :bps.walk
@for /f "tokens=2-9 delims=|" %%A in ('@"%SystemRoot%\System32\findstr.exe" /b /c:"@rem bpe|" "%bps.me%"') do @if /i "%%B" == "%bps.tag%" @if NOT defined bps.err @call :bps.ent "%%A" "%%C" "%%D" "%%E" "%%F" "%%G" "%%H"
@goto :eof
  :bps.ent
@set "bps.p=%~1"&@set "bps.b=%~2"&@set "bps.d=%~3"&@set "bps.a=%~4"&@set "bps.r=%~5"&@set "bps.e=%~6"&@set "bps.k=%~7"
  @if defined bps.sel @if /i NOT "%bps.sel%" == "%bps.p%" (@goto :eof)
@set "bps.p=%bps.p:/=\%"
@for %%P in ("%bps.p%") do @set "bps.file=%%~nxP"&@set "bps.stem=%%~nP"&@set "bps.ext=%%~xP"
@set "bps.t=%bps.d%"&@call :bps.tpl
@set "bps.d=%bps.t%"&@set "bps.t=%bps.a%"&@call :bps.tpl
@set "bps.a=%bps.t%"
  @if defined bps.dd (@set "bps.d=%bps.dd%")
@set "bps.tg=%bps.d%\%bps.a%"
  @if /i "%bps.do%" == "where" (@for %%T in ("%bps.tg%") do @echo(%%~T)
  @if /i "%bps.do%" == "where" (@goto :eof)
@call set "bps.m=%%bps.bm.%bps.b%%%"&@call set "bps.h=%%bps.bh.%bps.b%%%"&@call set "bps.z=%%bps.bz.%bps.b%%%"
  @if NOT defined bps.z (@set "bps.err=%bps.p%: block %bps.b% is missing from the index"&@set "bps.rc=3"&@goto :eof)
  @if /i "%bps.do%" == "verify" (@goto bps.ent.verify)
@set "bps.ok="
  @if exist "%bps.tg%" (@for %%F in ("%bps.tg%") do @if "%%~zF" == "%bps.z%" @set "bps.ok=1")
  @if defined bps.ok @if /i "%bps.k%" == "hash" (@call :bps.hash "%bps.tg%")
  @if defined bps.ok @if /i "%bps.k%" == "hash" @if /i NOT "%bps.hv%" == "%bps.h%" (@set "bps.ok=")
  @if NOT defined bps.ok (@call :bps.unpack)
  @if defined bps.err (@goto :eof)
  @if /i "%bps.e%" == "entry" (@call :bps.how)
@goto :eof
  :bps.ent.verify
  @if NOT exist "%bps.tg%" @for %%T in ("%bps.tg%") do @echo(missing  %%~T
  @if NOT exist "%bps.tg%" (@set "bps.rc=3"&@goto :eof)
@call :bps.hash "%bps.tg%"
  @if /i "%bps.hv%" == "%bps.h%" @for %%T in ("%bps.tg%") do @echo(ok       %%~T
  @if /i NOT "%bps.hv%" == "%bps.h%" @for %%T in ("%bps.tg%") do @echo(changed  %%~T
  @if /i NOT "%bps.hv%" == "%bps.h%" (@set "bps.rc=3")
@goto :eof
  :bps.tpl
  @if "%bps.t%" == "%bps.t:{=%" (@goto :eof)
@call set "bps.t=%%bps.t:{cache}=%bps.cache%%%"
@call set "bps.t=%%bps.t:{tmp}=%bps.tmp%%%"
@call set "bps.t=%%bps.t:{here}=%bps.here%%%"
@call set "bps.t=%%bps.t:{name}=%bps.name%%%"
@call set "bps.t=%%bps.t:{tag}=%bps.tag%%%"
@call set "bps.t=%%bps.t:{path}=%bps.p%%%"
@call set "bps.t=%%bps.t:{file}=%bps.file%%%"
@call set "bps.t=%%bps.t:{stem}=%bps.stem%%%"
@call set "bps.t=%%bps.t:{ext}=%bps.ext%%%"
@goto :eof
  :bps.unpack
@for %%F in ("%bps.tg%") do @if NOT exist "%%~dpF" @md "%%~dpF" >NUL 2>NUL
@set "bps.tf=%bps.tg%.%RANDOM%%RANDOM%.tmp"
  @if "%bps.z%" == "0" (@type NUL >"%bps.tf%"&@goto bps.unpack.put)
@call :bps.code %bps.b%
@"%SystemRoot%\System32\findstr.exe" /b /c:"%bps.c%" "%bps.me%" >"%bps.tf%.in"
  @if /i "%bps.m%" == "text" (@goto bps.unpack.text)
@"%SystemRoot%\System32\certutil.exe" -f -decode "%bps.tf%.in" "%bps.tf%.dec" >NUL 2>NUL
  @if /i "%bps.m%" == "cab" (@"%SystemRoot%\System32\expand.exe" "%bps.tf%.dec" "%bps.tf%" >NUL 2>NUL) else (@move /y "%bps.tf%.dec" "%bps.tf%" >NUL 2>NUL)
@goto bps.unpack.put
  :bps.unpack.text
@>"%bps.tf%" (@for /f "usebackq delims=" %%L in ("%bps.tf%.in") do @set "bps.l=%%L"&@setlocal EnableDelayedExpansion&@echo(!bps.l:~12!&@endlocal)
  :bps.unpack.put
@del "%bps.tf%.in" "%bps.tf%.dec" >NUL 2>NUL
  @if NOT exist "%bps.tf%" (@set "bps.err=%bps.p%: could not be unpacked into %bps.d%"&@set "bps.rc=3"&@goto :eof)
@call :bps.hash "%bps.tf%"
  @if /i NOT "%bps.hv%" == "%bps.h%" (@del "%bps.tf%" >NUL 2>NUL&@set "bps.err=%bps.p%: unpacked content does not match its sha256"&@set "bps.rc=3"&@goto :eof)
@move /y "%bps.tf%" "%bps.tg%" >NUL 2>NUL
  @if NOT errorlevel 1 (@goto :eof)
@del "%bps.tf%" >NUL 2>NUL
@for %%F in ("%bps.tg%") do @if "%%~zF" == "%bps.z%" (@goto :eof)
@set "bps.err=cannot write %bps.tg%; is it running?"&@set "bps.rc=4"
@goto :eof
  :bps.hash
@set "bps.hv="
  @if "%~z1" == "0" (@set "bps.hv=e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"&@goto :eof)
@for /f "skip=1 delims=" %%H in ('@"%SystemRoot%\System32\certutil.exe" -hashfile "%~1" SHA256 2^>NUL') do @if NOT defined bps.hv @set "bps.hv=%%H"
  @if defined bps.hv (@set "bps.hv=%bps.hv: =%")
@goto :eof
  :bps.code
@setlocal EnableDelayedExpansion
@set "c="
@for /l %%I in (11,-1,0) do @(set /a "x=(%1>>%%I)&1" >NUL&if !x! == 1 (set "c=!c!	") else (set "c=!c! "))
@endlocal&@set "bps.c=%c%"
@goto :eof
  :bps.how
@set "bps.x=%bps.r%"
  @if /i "%bps.r%" == "auto" (@for %%T in ("%bps.tg%") do @set "bps.x=%%~xT")
@for %%M in (.exe:exe .com:exe .bat:call .cmd:call .vbs:cscript .js:cscript .wsf:cscript .ps1:pwsh) do @for /f "tokens=1,2 delims=:" %%A in ("%%M") do @if /i "%bps.x%" == "%%A" @set "bps.x=%%B"
@set "bps.run="
  @if /i "%bps.x%" == "exe" @set bps.run="%bps.tg%"
  @if /i "%bps.x%" == "call" @set bps.run=call "%bps.tg%"
  @if /i "%bps.x%" == "cscript" @set bps.run="%SystemRoot%\System32\cscript.exe" //nologo "%bps.tg%"
  @if /i "%bps.x%" == "wscript" @set bps.run="%SystemRoot%\System32\wscript.exe" "%bps.tg%"
  @if /i "%bps.x%" == "pwsh" @set bps.run="%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%bps.tg%"
@goto :eof
  :bps.info
@echo(name     %bps.name%
@echo(default  %bps.default%
@for /f "tokens=2,3 delims=|" %%A in ('@"%SystemRoot%\System32\findstr.exe" /b /c:"@rem bpe|" "%bps.me%"') do @echo(  %%A@%%B
@goto :eof
  :bps.gc
@for /d %%D in ("%LOCALAPPDATA%\batpak\%bps.name%\*") do @if /i NOT "%%~nxD" == "%bps.tag%" @rd /s /q "%%~fD" >NUL 2>NUL&@echo(removed %%~fD
@goto :eof
@rem batpak-stub-end

@rem argp.parse(args...): goto main
@rem   parseCommandLineArgumentsInCallerFrame(commandLine)
:.argp.parse
@set ".argp.src=%~f0"&@set ".argp.name=%~n0"&@set ".argp.cli="
  @if NOT exist "%~f0" (@for %%E in (.cmd .bat) do @if exist "%~f0%%E" @set ".argp.src=%~f0%%E")
  :.argp.parse.init
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.begin
  @if defined .argp.err (@goto .argp.parse.fail)
  :.argp.parse.cap
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.pre
@(
  @echo on
  @for %%# in (%%#) do rem # %1 #
) >"%.argp.tmp%"
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.post
  @if defined .argp.end (@goto .argp.parse.run)
@shift /1
@goto .argp.parse.cap
  :.argp.parse.run
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.step
  @if defined .argp.err (@goto .argp.parse.fail)
  @if defined .argp.done (@goto .argp.parse.done)
@call :%.argp.hit%
  @if defined .argp.halt (@set ".argp.halt="&@goto .std.err.out)
@goto .argp.parse.run
  :.argp.parse.done
  @if defined .argp.cli (@echo(argc=%argc%&@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean&@set "ERRORLEVEL=0"&@goto .std.err.out)
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean
@goto main
  :.argp.parse.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@goto .std.err.out

@rem argp.next(): void
@rem   returnFromHandlerToParser()
:.argp.next
@goto :eof

@rem argp.stop(): void in env:.argp.halt
@rem   endProgramFromHandler()
:.argp.stop
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean all
@set ".argp.halt=1"&@goto :eof

@rem argp.take(): goto .argp.ret
@rem   takeValueForHandler()
:.argp.take
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.pop
@goto %.argp.ret%

@rem argp.peek(): goto .argp.ret
@rem   lookAtNextWordForHandler()
:.argp.peek
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.look
@goto %.argp.ret%

@rem argp.need(): void in env:.argp.halt ERRORLEVEL
@rem   failForMissingValue()
:.argp.need
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.need.err
  :.argp.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@set ".argp.halt=1"&@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
