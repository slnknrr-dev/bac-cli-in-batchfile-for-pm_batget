# bac

Compiler for banix: builds one batch file from a command and every library it calls.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.1 |
| category | dev |
| bin | `bac` |
| depends | [argp][] |
| license | MIT |

```bat
bac [-o out.bat] source.cmd
```

Every `@call "%~dp0..\..\.balib\<id>\<lib>.cmd" :label` becomes `@call :label`, and the blocks of that library are embedded before the first `:.std.*` block; libraries called by libraries follow. The result runs without any banix folder around it. `bac` builds itself.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install bac
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version. Every command also comes as one `.bat` file in the release.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
