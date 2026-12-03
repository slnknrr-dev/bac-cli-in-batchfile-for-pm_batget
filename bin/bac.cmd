@rem bac([-o out.bat] source.cmd): N in env:ERRORLEVEL
@rem   compileModularBatchFileIntoSingleFile(sourceFile, outputFile)
:bac
@set ".bac.o="
@goto .argp.parse

@rem arg: -o --output
:arg[-o][--output]
@set ".argp.ret=bac.o"&@goto .argp.take
  :bac.o
  @if defined .argp.end (@goto .argp.need)
@set .bac.o=%.argp.e%
@goto .argp.next

@rem arg: -h --help
:arg[-h][--help][-?]
@echo usage: %~n0 [-o out.bat] source.cmd
@echo   builds one batch file from source.cmd and every library it calls as
@echo     @call "%%~dp0..\..\.balib\<pkg>\<lib>.cmd" :label
@echo   each such call becomes @call :label; the blocks of each library are embedded
@echo   before the first :.std.* block, and libraries called by libraries follow
@echo   -o  output file; default: the source name with .bat, next to the source
@echo   a line longer than 4000 characters in any file stops the run unchanged,
@echo   because find.exe, which numbers the lines, would cut it
@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   rewriteSourceThenEmbedEveryCalledLibrary()
:main
  @if NOT "%argc%" == "1" (@set ".bac.err=usage: %~n0 [-o out.bat] source.cmd"&@goto main.fail)
@for /f "tokens=1* delims==" %%A in ('@set argv[1] 2^>NUL') do @if "%%A" == "argv[1]" @set ".bac.src=%%~fB"
  @if NOT exist "%.bac.src%" (@set ".bac.err=source not found: %.bac.src%"&@goto main.fail)
@for %%F in ("%.bac.src%") do @set ".bac.root=%%~dpF..\.."&@if NOT defined .bac.o @set ".bac.o=%%~dpnF.bat"
@for %%F in ("%.bac.root%") do @set ".bac.root=%%~fF"
@for %%F in ("%.bac.o%") do @set ".bac.o=%%~fF"
  @if /i "%.bac.o%" == "%.bac.src%" (@set ".bac.err=output would overwrite the source: %.bac.o%"&@goto main.fail)
@set ".bac.q=|"&@set ".bac.seen=|"&@set ".bac.libs=0"
@set ".bac.in=%.bac.src%"&@set ".bac.out=%.bac.o%"&@call :.bac.rewrite
  @if defined .bac.err (@goto main.fail)
  :main.lib
@set ".bac.lib="
@for /f "tokens=1* delims=|" %%A in ("%.bac.q%") do @set ".bac.lib=%%A"&@set ".bac.q=|%%B"
  @if NOT defined .bac.lib (@goto main.end)
@set ".bac.lf=%.bac.root%\.balib\%.bac.lib%.cmd"
  @if NOT exist "%.bac.lf%" (@set ".bac.err=library not found: %.bac.lf%"&@goto main.fail)
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.tmp.new
@set ".bac.f=%.argp.tmp%"&@set ".argp.tmp="
@set ".bac.in=%.bac.lf%"&@set ".bac.out=%.bac.f%"&@call :.bac.rewrite
  @if NOT defined .bac.err (@set ".bac.t=%.bac.o%"&@call :.bac.apply)
@del "%.bac.f%" >NUL 2>NUL
  @if defined .bac.err (@goto main.fail)
@set /a ".bac.libs+=1"
@goto main.lib
  :main.end
@echo(%.bac.o% (%.bac.libs% libraries)
@call :bac.args.clean&@call :.bac.clean
@set "ERRORLEVEL=0"&@goto .std.err.out
  :main.fail
@for /f "delims=" %%E in ("%.bac.err%") do @echo [%~n0] %%E>&2
@call :bac.args.clean&@call :.bac.clean
@set "ERRORLEVEL=2"&@goto .std.err.out

@rem bac.argsClean(): void
@rem   removeParseResults()
:bac.args.clean
@for %%P in (argv[ argk[) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="
@goto :eof

@rem bac.rewrite(): void in env:.bac.q .bac.seen .bac.err
@rem   replaceLibraryFileCallsWithLabelCalls(fileIn.bac.in, fileOut.bac.out)
:.bac.rewrite
@set ".bac.long="
@for /f "delims=" %%L in ('@type "%.bac.in%" ^| "%WinDir%\System32\find.exe" /n /v ""') do @set ".bac.l=%%L"&@call :.bac.rewrite.long
  @if defined .bac.long (@set ".bac.err=line %.bac.long% of %.bac.in% is longer than 4000 characters; find.exe would cut it, so nothing was written"&@goto :eof)
@>"%.bac.out%" (
  @for /f "delims=" %%L in ('@type "%.bac.in%" ^| "%WinDir%\System32\find.exe" /n /v ""') do @set ".bac.l=%%L"&@call :.bac.rewrite.line
)
  @if errorlevel 1 (@set ".bac.err=cannot write %.bac.out%")
@set ".bac.l="
@goto :eof
  :.bac.rewrite.long
  @if defined .bac.long (@goto :eof)
@set ".bac.c=%.bac.l:~4000,1%"
  @if NOT defined .bac.c (@goto :eof)
@set ".bac.c=%.bac.l:~0,12%"
@set ".bac.c=%.bac.c:"=%"
@for /f "delims=[]" %%N in ("%.bac.c%") do @set ".bac.long=%%N"
@goto :eof
  :.bac.rewrite.line
@setlocal EnableDelayedExpansion
@set "l=!.bac.l:*]=!"&@set "ids="
  :.bac.rewrite.next
  @if NOT defined l (@goto .bac.rewrite.emit)
@set "m=!l:"%%~dp0..\..\.balib\={bac}!"
  @if "!m!" == "!l!" (@goto .bac.rewrite.emit)
@set "m=!m:*{bac}=!"
@for /f "tokens=1 delims=." %%I in ("!m!") do @set "ids=!ids! %%I"&@set "l=!l:"%%~dp0..\..\.balib\%%I.cmd" =!"
@goto .bac.rewrite.next
  :.bac.rewrite.emit
@echo(!l!
  @if "!ids!" == "" (@endlocal&@goto :eof)
@for /f "delims=" %%A in ("!ids!") do @endlocal&@set ".bac.found=%%A"
@for %%I in (%.bac.found%) do @call :.bac.enqueue %%I
@set ".bac.found="
@goto :eof
  :.bac.enqueue
@call set ".bac.k2=%%.bac.seen:|%~1|=%%"
  @if NOT "%.bac.k2%" == "%.bac.seen%" (@goto :eof)
@set ".bac.seen=%.bac.seen%%~1|"&@set ".bac.q=%.bac.q%%~1|"
@goto :eof

@rem bac.apply(): void in env:.bac.err .bac.self
@rem   applyOneLibraryToTarget(targetIn.bac.t, libraryIn.bac.f)
:.bac.apply
@for /f "delims==" %%V in ('@set .bac.x. 2^>NUL') do @set "%%V="
@set ".bac.long="
@set ".bac.sf=%.bac.t%"&@call :.bac.scan t
@set ".bac.sf=%.bac.f%"&@call :.bac.scan l
  @if defined .bac.long (@set ".bac.err=line %.bac.long% is longer than 4000 characters; find.exe would cut it, so nothing was written. Split it, e.g. @set x=part1 and @set x=%%x%%part2"&@goto :eof)
@set ".bac.ll=|"&@set ".bac.tl=|"&@set ".bac.ins="
@call set ".bac.n=%%.bac.x.l.n%%"
@for /l %%I in (1,1,%.bac.n%) do @call :.bac.plan.lib %%I
@call set ".bac.n=%%.bac.x.t.n%%"
@for /l %%I in (1,1,%.bac.n%) do @call :.bac.plan.target %%I
@call set ".bac.n=%%.bac.x.l.n%%"
@for /l %%I in (1,1,%.bac.n%) do @call :.bac.plan.std %%I
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.tmp.new
@set ".bac.out=%.argp.tmp%"&@set ".argp.tmp="
@>"%.bac.out%" (
  @for /f "tokens=1* delims=]" %%A in ('@type "%.bac.t%" ^| "%WinDir%\System32\find.exe" /n /v ""') do @set ".bac.N=%%A"&@call :.bac.emit.t&@if defined .bac.keep @echo(%%B
  @if NOT defined .bac.rm @if NOT defined .bac.ins @call :.bac.emit.lib i
  @if NOT defined .bac.rm @call :.bac.emit.lib a
)
  @if /i "%.bac.t%" == "%~f0" (@set ".bac.self=%.bac.out%"&@goto :eof)
@copy /y "%.bac.out%" "%.bac.t%" >NUL
  @if errorlevel 1 (@set ".bac.err=cannot write %.bac.t%")
@del "%.bac.out%" >NUL 2>NUL
@goto :eof
  :.bac.plan.lib
@call set ".bac.lb=%%.bac.x.l.l[%~1]%%"
  @if /i "%.bac.lb:~0,5%" == ".std." (@goto :eof)
@set ".bac.ll=%.bac.ll%%.bac.lb%|"
@call :.bac.mark l %~1 i
@goto :eof
  :.bac.plan.target
@call set ".bac.lb=%%.bac.x.t.l[%~1]%%"
@set ".bac.tl=%.bac.tl%%.bac.lb%|"
@call set ".bac.k2=%%.bac.ll:|%.bac.lb%|=%%"
  @if NOT "%.bac.k2%" == "%.bac.ll%" (@call :.bac.mark t %~1 d&@goto :eof)
  @if defined .bac.ins (@goto :eof)
  @if /i "%.bac.lb:~0,5%" == ".std." (@call set ".bac.ins=%%.bac.x.t.s[%~1]%%")
@goto :eof
  :.bac.plan.std
@call set ".bac.lb=%%.bac.x.l.l[%~1]%%"
  @if /i NOT "%.bac.lb:~0,5%" == ".std." (@goto :eof)
@call set ".bac.k2=%%.bac.tl:|%.bac.lb%|=%%"
  @if "%.bac.k2%" == "%.bac.tl%" (@call :.bac.mark l %~1 a)
@goto :eof

@rem bac.mark(prefix, block, mark): void in env:.bac.x.<mark>[line]
@rem   markLinesOfBlock(filePrefix, blockIndex, markName)
:.bac.mark
@call set ".bac.ms=%%.bac.x.%~1.s[%~2]%%"
@call set ".bac.me=%%.bac.x.%~1.e[%~2]%%"
@for /l %%N in (%.bac.ms%,1,%.bac.me%) do @set ".bac.x.%~3[%%N]=1"
@goto :eof

@rem bac.scan(prefix): void in env:.bac.x.<prefix>.*
@rem   splitFileIntoLabelBlocks(fileIn.bac.sf, arrayPrefix)
:.bac.scan
@set ".bac.sp=%~1"&@set ".bac.run="&@set ".bac.last=0"&@set ".bac.x.%~1.n=0"
@for /f "delims=" %%L in ('@type "%.bac.sf%" ^| "%WinDir%\System32\find.exe" /n /v ""') do @set ".bac.l=%%L"&@call :.bac.scan.line
@call :.bac.scan.close %.bac.last%
@goto :eof
  :.bac.scan.line
@set ".bac.c=%.bac.l:~4000,1%"
  @if defined .bac.c (@call :.bac.scan.long&@set ".bac.run="&@goto :eof)
@set ".bac.l=%.bac.l:"={q}%"
@for /f "delims=[]" %%N in ("%.bac.l%") do @set ".bac.N=%%N"
@set ".bac.tx=%.bac.l:*]=%"&@set ".bac.last=%.bac.N%"
  @if NOT defined .bac.tx (@set ".bac.run="&@goto :eof)
  @if "%.bac.tx:~0,1%" == "]" (@set ".bac.x.%.bac.sp%.rt[%.bac.N%]=%.bac.tx%")
  @if /i "%.bac.tx:~0,4%" == "@rem" (@goto .bac.scan.rem)
  @if NOT "%.bac.tx:~0,1%" == ":" (@set ".bac.run="&@goto :eof)
  @if "%.bac.tx:~0,2%" == "::" (@set ".bac.run="&@goto :eof)
@for /f "tokens=1 delims=: " %%T in ("%.bac.tx%") do @set ".bac.lb=%%T"
  @if NOT defined .bac.run (@set ".bac.run=%.bac.N%")
@set /a ".bac.ce=%.bac.run%-1"
@call :.bac.scan.close %.bac.ce%
@set /a ".bac.x.%.bac.sp%.n+=1"
@call set ".bac.bi=%%.bac.x.%.bac.sp%.n%%"
@set ".bac.x.%.bac.sp%.s[%.bac.bi%]=%.bac.run%"
@set ".bac.x.%.bac.sp%.l[%.bac.bi%]=%.bac.lb%"
@set ".bac.run="
@goto :eof
  :.bac.scan.long
  @if defined .bac.long (@goto :eof)
@set ".bac.c=%.bac.l:~0,12%"
@set ".bac.c=%.bac.c:"=%"
@for /f "delims=[]" %%N in ("%.bac.c%") do @set ".bac.long=%%N of %.bac.sf%"
@goto :eof
  :.bac.scan.rem
  @if NOT defined .bac.run (@set ".bac.run=%.bac.N%")
@goto :eof
  :.bac.scan.close
@call set ".bac.bi=%%.bac.x.%.bac.sp%.n%%"
  @if "%.bac.bi%" == "0" (@goto :eof)
@set ".bac.x.%.bac.sp%.e[%.bac.bi%]=%~1"
@goto :eof

@rem bac.emitT(): void in env:.bac.keep
@rem   decideTargetLineAndInsertLibrary(lineNumberIn.bac.N)
:.bac.emit.t
@set ".bac.N=%.bac.N:~1%"&@set ".bac.keep=1"
  @if NOT defined .bac.rm @if "%.bac.N%" == "%.bac.ins%" (@call :.bac.emit.lib i)
@call set ".bac.k2=%%.bac.x.d[%.bac.N%]%%"
  @if defined .bac.k2 (@set ".bac.keep="&@goto :eof)
@call set ".bac.k2=%%.bac.x.t.rt[%.bac.N%]%%"
  @if defined .bac.k2 (@set ".bac.keep="&@call :.bac.emit.raw)
@goto :eof

@rem bac.emitLib(mark): void
@rem   writeMarkedLibraryLines(markName)
:.bac.emit.lib
@set ".bac.mk=%~1"
@for /f "tokens=1* delims=]" %%A in ('@type "%.bac.f%" ^| "%WinDir%\System32\find.exe" /n /v ""') do @set ".bac.M=%%A"&@call :.bac.emit.l&@if defined .bac.lk @echo(%%B
@goto :eof
  :.bac.emit.l
@set ".bac.M=%.bac.M:~1%"&@set ".bac.lk="
@call set ".bac.k2=%%.bac.x.%.bac.mk%[%.bac.M%]%%"
  @if NOT defined .bac.k2 (@goto :eof)
@call set ".bac.k2=%%.bac.x.l.rt[%.bac.M%]%%"
  @if defined .bac.k2 (@call :.bac.emit.raw&@goto :eof)
@set ".bac.lk=1"
@goto :eof

@rem bac.emitRaw(): void
@rem   writeLineThatStartsWithBracket(neutralTextIn.bac.k2)
:.bac.emit.raw
@set ".bac.e=%.bac.k2:^=^^%"
@set ".bac.e=%.bac.e:&=^&%"
@set ".bac.e=%.bac.e:|=^|%"
@set ".bac.e=%.bac.e:<=^<%"
@set ".bac.e=%.bac.e:>=^>%"
@echo(%.bac.e:{q}=^"%
@goto :eof

@rem bac.clean(): void
@rem   removePreprocessorVariables()
:.bac.clean
@for /f "delims==" %%V in ('@set .bac. 2^>NUL') do @set "%%V="
@goto :eof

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
