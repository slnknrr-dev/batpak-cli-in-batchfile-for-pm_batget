@echo off
rem batpak builds a pack from a manifest, prints it back, and applies changed manifests.
setlocal
set "W=%TEMP%\batpak-test.%RANDOM%%RANDOM%"
md "%W%\src\lib\sub"
set "LOCALAPPDATA=%W%\appdata"
set "BP=%BIN%\batpak"
set "P=%W%\ash.bat"
>"%W%\src\ash.vbs" echo WScript.Echo "ash " ^& WScript.Arguments(0)
>"%W%\src\lib\a.txt" echo a
>"%W%\src\lib\sub\b.txt" echo b
>"%W%\src\lib\skip.bak" echo skip
>"%W%\src\tool.bin" echo tool
>"%W%\ash.ini" (
  echo # ash release
  echo name=ash
  echo default=v0.3.0
  echo(
  echo [bin/ash.vbs@v0.3.0]
  echo src=src/ash.vbs
  echo save-src=1
  echo run=cscript
  echo entry=1
  echo(
  echo [lib/*@v0.3.0]
  echo src=src/lib/
  echo recursive=1
  echo exclude=*.bak
  echo(
  echo [tool.bin@v0.2.0]
  echo src=src/tool.bin
  echo method=raw
)

echo == apply to a new pack
call "%BP%" apply "%P%" "%W%\ash.ini"
echo rc %errorlevel%
call "%BP%" ls "%P%" -a
call "%BP%" tag "%P%"
echo == ini
call "%BP%" ini "%P%" -o "%W%\ash2.ini"
type "%W%\ash2.ini"
echo == apply the printed manifest: nothing changes
call "%BP%" show "%P%" | findstr /b /c:"entries" /c:"blocks"
call "%BP%" -q apply "%P%" "%W%\ash2.ini"
echo rc %errorlevel%
call "%BP%" show "%P%" | findstr /b /c:"entries" /c:"blocks"
echo == drop a section, change a property
findstr /v /c:"tool.bin" /c:"method=raw" "%W%\ash.ini" >"%W%\ash3.ini"
>>"%W%\ash3.ini" echo [lib/a.txt@v0.3.0]
>>"%W%\ash3.ini" echo check=hash
call "%BP%" apply "%P%" "%W%\ash3.ini"
echo rc %errorlevel%
call "%BP%" tag "%P%"
call "%BP%" show "%P%" lib/a.txt | findstr /b /c:"check"
call "%P%" works
echo rc %errorlevel%
echo == errors
>"%W%\bad.ini" (echo [nosuch.txt@v1]&echo check=hash)
call "%BP%" apply "%P%" "%W%\bad.ini" 2>&1
echo rc %errorlevel%
>"%W%\bad2.ini" (echo [notag.txt]&echo src=src/tool.bin)
call "%BP%" apply "%P%" "%W%\bad2.ini" 2>&1
echo rc %errorlevel%
rd /s /q "%W%" >NUL 2>&1
