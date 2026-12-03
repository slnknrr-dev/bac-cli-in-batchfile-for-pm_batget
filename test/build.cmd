@echo off
rem bac builds a small command that calls argp into one file, which then runs anywhere.
setlocal
set "D=%ROOT%\.babin\bactest"
md "%D%" 2>NUL
copy /y hello.src "%D%\hello.cmd" >NUL
rem append the local blocks of argp, as every command carries them
set "copy="
>>"%D%\hello.cmd" (for /f "tokens=1* delims=]" %%A in ('type "%LIB%\argp\argp.cmd" ^| "%SystemRoot%\System32\find.exe" /n /v ""') do @(
  if "%%B" == "@rem argp.parse(args...): goto main" set "copy=1"
  if defined copy echo(%%B
))
call "%BIN%\bac" -o "%TEMP%\banix-hello.bat" "%D%\hello.cmd" >NUL
echo bac: %errorlevel%
"%SystemRoot%\System32\findstr.exe" /c:".balib\" "%TEMP%\banix-hello.bat" >NUL && echo FAIL a library file is still called || echo ok no library file is called
call "%TEMP%\banix-hello.bat"
call "%TEMP%\banix-hello.bat" -n banix
call "%TEMP%\banix-hello.bat" --shout --name "big world"
call "%TEMP%\banix-hello.bat" -n 2>&1
echo exit %errorlevel%
call "%TEMP%\banix-hello.bat" --nope 2>&1
echo exit %errorlevel%
del "%TEMP%\banix-hello.bat" >NUL 2>&1
rd /s /q "%D%" >NUL 2>&1
