@echo off
rem batpak edits a pack in place: rename, properties, new content, tags, removal; the pack runs the default tag.
setlocal
set "W=%TEMP%\batpak-test.%RANDOM%%RANDOM%"
md "%W%\src"
set "LOCALAPPDATA=%W%\appdata"
set "BP=%BIN%\batpak"
set "P=%W%\p.bat"
>"%W%\src\hi.vbs" echo WScript.Echo "this is v1"
>"%W%\src\notes.txt" echo some notes
>"%W%\src\data.bin" echo 0123456789
call "%BP%" -q pack "%P%" "%W%\src\hi.vbs" -t v1 -e -S
call "%BP%" -q add "%P%" "%W%\src\notes.txt" "%W%\src\data.bin"

echo == mv
call "%BP%" mv "%P%" notes.txt docs/notes.txt
echo rc %errorlevel%
echo == set
call "%BP%" set "%P%" data.bin --as "{stem}-{tag}{ext}" -m raw -c hash
echo rc %errorlevel%
call "%BP%" ls "%P%" -l
echo == update from the saved source path
>>"%W%\src\hi.vbs" echo WScript.Echo "v1, updated"
call "%BP%" update "%P%" hi.vbs
echo rc %errorlevel%
call "%BP%" show "%P%" hi.vbs | findstr /b /c:"src" /c:"size" /c:"method"
call "%P%"
call "%BP%" update "%P%" data.bin 2>&1
echo rc %errorlevel%
echo == tags
call "%BP%" tag "%P%" add v2 --from v1
echo rc %errorlevel%
>"%W%\src\hi2.vbs" echo WScript.Echo "this is v2"
call "%BP%" update "%P%" hi.vbs@v2 "%W%\src\hi2.vbs"
call "%BP%" tag "%P%"
call "%BP%" ls "%P%" -a
call "%BP%" show "%P%" | findstr /b /c:"entries" /c:"blocks"
call "%BP%" tag "%P%" default v2
call "%P%"
echo rc %errorlevel%
call "%P%" --batpak-gc >NUL
if exist "%W%\appdata\batpak\p\v1" (echo FAIL gc kept v1) else (echo ok gc removed v1)
call "%BP%" tag "%P%" mv v1 old
call "%BP%" tag "%P%" rm v2 2>&1
echo rc %errorlevel%
call "%BP%" tag "%P%" rm old
call "%BP%" tag "%P%"
echo == rm
call "%BP%" rm "%P%" "docs/*"
call "%BP%" rm "%P%" "nothing*" 2>&1
echo rc %errorlevel%
call "%BP%" ls "%P%"
echo == conflicts
call "%BP%" -q x "%P%" hi.vbs -d "%W%\out"
call "%BP%" x "%P%" hi.vbs -d "%W%\out" 2>NUL
echo rc %errorlevel%
call "%BP%" x "%P%" hi.vbs -d "%W%\out" -o
type "%W%\out\hi.vbs"
call "%BP%" mv "%P%" hi.vbs hi.vbs@zz 2>&1
echo rc %errorlevel%
call "%BP%" set "%P%" "*" -e 2>&1
echo rc %errorlevel%
echo == verify
call "%BP%" verify "%P%"
echo rc %errorlevel%
rd /s /q "%W%" >NUL 2>&1
