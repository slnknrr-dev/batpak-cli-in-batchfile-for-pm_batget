@echo off
rem A pack in a folder named with spaces, parentheses, & and !: templates, an empty file, check=hash and extract -d.
setlocal
set "W=%TEMP%\batpak-test.%RANDOM%%RANDOM%"
set "D=%W%\odd (x86) & co!"
md "%W%\src"
md "%D%"
set "LOCALAPPDATA=%W%\appdata"
set "BP=%BIN%\batpak"
set "P=%D%\my pack.bat"
>"%W%\src\run.cmd" echo @echo run.cmd got %%*
type NUL >"%W%\src\empty.dat"
>"%W%\src\data.bin" echo 0123456789

call "%BP%" pack "%P%" "%W%\src\run.cmd" -n mine -t 1.0 -e -c hash
echo rc %errorlevel%
call "%BP%" add "%P%" "%W%\src\empty.dat" -d "{here}\side" --as "{file}"
call "%BP%" add "%P%" "%W%\src\data.bin" -d "{tmp}" --as "{name}-{stem}{ext}"
call "%BP%" ls "%P%" -l
echo == run
call "%P%" one "two three"
echo rc %errorlevel%
echo == a second argument with quotes reaches the payload
call "%P%" -c "say ""hi"" & more"
echo rc %errorlevel%
echo == called by a path without the extension
call "%D%\my pack" plain
echo rc %errorlevel%
if exist "%D%\side\empty.dat" (echo ok empty file in {here}\side) else (echo FAIL empty file missing)
if exist "%TEMP%\batpak\mine\1.0\mine-data.bin" (echo ok data in {tmp} as {name}-{stem}{ext}) else (echo FAIL data missing)
echo == a changed cached file is unpacked again with check=hash
>"%W%\appdata\batpak\mine\1.0\run.cmd" echo @echo tampered
call "%P%" again
echo == extract -d
call "%P%" --batpak-extract -d "%D%\ex"
echo rc %errorlevel%
dir /b "%D%\ex"
echo == the pack verifies its cache
call "%P%" --batpak-verify >NUL
echo rc %errorlevel%
echo == no default tag
call "%BP%" -y tag "%P%" rm 1.0
call "%P%" 2>&1
echo rc %errorlevel%
rd /s /q "%TEMP%\batpak\mine" >NUL 2>&1
rd "%TEMP%\batpak" >NUL 2>&1
rd /s /q "%W%" >NUL 2>&1
