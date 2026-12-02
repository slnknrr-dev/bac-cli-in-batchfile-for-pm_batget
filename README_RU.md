# bac

Компилятор banix: собирает один batch-файл из команды и всех библиотек, которые она вызывает.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | dev |
| bin | `bac` |
| depends | [argp][] |
| license | MIT |

```bat
bac [-o out.bat] source.cmd
```

Каждый `@call "%~dp0..\..\.balib\<id>\<lib>.cmd" :label` становится `@call :label`, а блоки библиотеки встраиваются перед первым блоком `:.std.*`; библиотеки, вызванные библиотеками, — следом. Результат работает без папок banix вокруг. `bac` собирает сам себя.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install bac
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией. Каждая команда есть и одним файлом `.bat` в релизе.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
