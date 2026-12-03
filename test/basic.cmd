@echo off
rem batpak builds a pack of a script, text, binary and exe files, lists and extracts them, and the pack runs its entry.
setlocal
set "W=%TEMP%\batpak-test.%RANDOM%%RANDOM%"
md "%W%\src\lib\sub"
set "LOCALAPPDATA=%W%\appdata"
set "BP=%BIN%\batpak"
set "P=%W%\p.bat"
>"%W%\src\hi.vbs" echo WScript.Echo "hello, args: " ^& WScript.Arguments.Count
>>"%W%\src\hi.vbs" echo If WScript.Arguments.Count ^> 0 Then WScript.Echo "first: " ^& WScript.Arguments(0)
>>"%W%\src\hi.vbs" echo WScript.Quit 7
>"%W%\src\lib\notes.txt" echo line one!
>>"%W%\src\lib\notes.txt" echo(
>>"%W%\src\lib\notes.txt" echo   indented %%PATH%% ^^caret ^& amp
>"%W%\h.txt" (for /l %%I in (1,1,64) do echo 00 01 02 7f 80 fe ff 0d 0a 1a 41 42 43 20 09 3b)
certutil -f -decodehex "%W%\h.txt" "%W%\src\lib\sub\blob.bin" >NUL
type NUL >"%W%\src\lib\empty.dat"
copy /y "%SystemRoot%\System32\whoami.exe" "%W%\src\who.exe" >NUL

echo == pack
call "%BP%" pack "%P%" "%W%\src\hi.vbs" -t v1 -e
echo rc %errorlevel%
echo == add a folder, skipping *.dat
call "%BP%" add "%P%" "%W%\src\lib" -r -p lib -x "*.dat"
echo rc %errorlevel%
echo == add an exe as raw
call "%BP%" add "%P%" "%W%\src\who.exe" -m raw
echo rc %errorlevel%
echo == ls
call "%BP%" ls "%P%"
call "%BP%" ls "%P%" "lib/*"
echo == show
call "%BP%" show "%P%" | findstr /v /b /c:"size"
call "%BP%" show "%P%" lib/sub/blob.bin
echo == cat
call "%BP%" cat "%P%" lib/notes.txt
echo == x
call "%BP%" x "%P%" "lib/*" -d "%W%\out"
fc /b "%W%\out\lib\sub\blob.bin" "%W%\src\lib\sub\blob.bin" >NUL && echo ok blob extracted as packed || echo FAIL blob differs
fc /b "%W%\out\lib\notes.txt" "%W%\src\lib\notes.txt" >NUL && echo ok text extracted as packed || echo FAIL text differs
echo == verify
call "%BP%" verify "%P%"
echo rc %errorlevel%
echo == run
call "%P%" a1 "b 2"
echo rc %errorlevel%
call "%P%" again
echo rc %errorlevel%
echo == where
for /f "delims=" %%L in ('call "%P%" --batpak-where') do @set "l=%%L"&call echo %%l:%W%=W%%
echo == cache
call "%P%" --batpak-verify >NUL
echo verify rc %errorlevel%
fc /b "%W%\appdata\batpak\p\v1\lib\sub\blob.bin" "%W%\src\lib\sub\blob.bin" >NUL && echo ok blob cached as packed || echo FAIL cached blob differs
echo == info
call "%P%" --batpak-info
echo == run an exe entry
call "%BP%" -q set "%P%" who.exe -e
call "%P%" >NUL
echo rc %errorlevel%
echo == errors
call "%BP%" add "%P%" "%W%\src\who.exe" 2>&1
echo rc %errorlevel%
call "%BP%" ls "%P%" nothing 2>&1
echo rc %errorlevel%
call "%BP%" frob "%P%" 2>&1
echo rc %errorlevel%
call "%BP%" add "%W%\nope.bat" "%W%\src\who.exe" 2>NUL
echo rc %errorlevel%
call "%BP%" add "%P%" "%W%\src\lib" 2>NUL
echo rc %errorlevel%
rd /s /q "%W%" >NUL 2>&1
