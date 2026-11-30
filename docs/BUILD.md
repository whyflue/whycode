# Сборка и запуск WhyCode

## Требования

- **Qt 6.4** или новее с модулями `core`, `gui`, `widgets`.
- Компилятор **MinGW 64-bit** (проверено на Qt 6.4.0 + MinGW 11.2.0).
- **Qt Creator**, **Visual Studio Code** или qmake + mingw32-make в `PATH`.
- C++17 — уже включён в `WhyCode.pro` (`CONFIG += c++17`).

Проект использует qmake. CMake-файла в проекте нет.

## Сборка в Qt Creator

1. Откройте `WhyCode.pro`.
2. Выберите kit **Desktop Qt 6.4.0 MinGW 64-bit**.
3. Нажмите **Build** (молоток) или `Ctrl+B`.
4. Нажмите **Run** (`Ctrl+R`).

Qt Creator создаст отдельную папку `build-WhyCode-...` рядом с проектом. Она не входит в репозиторий.

## Сборка в Visual Studio Code

В репозитории уже лежат готовые настройки в `.vscode/`. Они рассчитаны на Qt 6.4.0 + MinGW 11.2.0 из `E:\Qt`.

### Что установить

1. Откройте VS Code.
2. Установите расширение **C/C++** (`ms-vscode.cpptools`).
3. Откройте **папку проекта**, а не отдельный файл:

   ```powershell
   code E:\VibeWhyCode
   ```

   Важно: VS Code должен видеть корень `E:\VibeWhyCode`, иначе `${workspaceFolder}` в задачах будет указывать не туда.

### Как собрать и запустить

| Действие | Как сделать |
|----------|-------------|
| Собрать проект | `Ctrl+Shift+B` или **Terminal → Run Build Task** |
| Запустить с отладчиком | `F5` (перед запуском сам соберёт проект) |
| Просто запустить | **Terminal → Run Task → WhyCode: run** |
| Очистить сборку | **Terminal → Run Task → WhyCode: clean** |
| Пересобрать с нуля | `WhyCode: clean`, затем `Ctrl+Shift+B` |

После первой сборки появится `E:\VibeWhyCode\build\debug\WhyCode.exe`.

Задачи из `.vscode/tasks.json`:

- `WhyCode: qmake` — создаёт `build\` и генерирует Makefile.
- `WhyCode: build` — вызывает `mingw32-make -j4` (задача по умолчанию для `Ctrl+Shift+B`).
- `WhyCode: run` — собирает и запускает `debug\WhyCode.exe`.
- `WhyCode: clean` — удаляет папку `build`.

Отладка настраивается в `.vscode/launch.json`: `F5` запускает `gdb` из MinGW и добавляет DLL Qt в `PATH`. Точки останова работают как обычно.

### Если Qt установлен в другую папку

Пути `E:\Qt\6.4.0\mingw_64` и `E:\Qt\Tools\mingw1120_64` встречаются в трёх файлах:

- `.vscode/tasks.json` — команды `qmake` и `mingw32-make`.
- `.vscode/launch.json` — `PATH` и путь к `gdb.exe`.
- `.vscode/c_cpp_properties.json` — IntelliSense и путь к `g++.exe`.

Замените их на свои. Пути можно посмотреть в Qt Maintenance Tool или в Qt Creator: **Tools → Options → Kits**.

### Если IntelliSense не видит Qt-заголовки

1. Убедитесь, что расширение **C/C++** установлено.
2. Нажмите `Ctrl+Shift+P` → **C/C++: Edit Configurations (UI)**.
3. Проверьте, что выбран конфиг **Win32 (MinGW)** и путь к компилятору существует.
4. Перезагрузите окно: `Ctrl+Shift+P` → **Developer: Reload Window**.

## Сборка из командной строки

### PowerShell

```powershell
$env:PATH = "E:\Qt\6.4.0\mingw_64\bin;E:\Qt\Tools\mingw1120_64\bin;$env:PATH"

Set-Location E:\VibeWhyCode
New-Item -ItemType Directory -Force build | Out-Null
Set-Location build

qmake ..\WhyCode.pro -spec win32-g++ "CONFIG+=debug"
mingw32-make -j4

.\debug\WhyCode.exe
```

Для release-сборки:

```powershell
qmake ..\WhyCode.pro -spec win32-g++ "CONFIG+=release"
mingw32-make -j4
.\release\WhyCode.exe
```

### cmd.exe

```bat
set PATH=E:\Qt\6.4.0\mingw_64\bin;E:\Qt\Tools\mingw1120_64\bin;%PATH%
cd /d E:\VibeWhyCode
if not exist build mkdir build
cd build
qmake ..\WhyCode.pro -spec win32-g++ "CONFIG+=debug"
mingw32-make -j4
debug\WhyCode.exe
```

## Чистая пересборка

Если менялись `.pro`, `.qrc` или `.ui` и сборка ведёт себя странно:

```powershell
Remove-Item build -Recurse -Force
New-Item -ItemType Directory build | Out-Null
Set-Location build
qmake ..\WhyCode.pro -spec win32-g++
mingw32-make -j4
```

## Запуск без Qt Creator

При запуске из проводника Windows приложению нужны DLL Qt. Скопируйте их рядом с `.exe`:

```powershell
$env:PATH = "E:\Qt\6.4.0\mingw_64\bin;$env:PATH"
windeployqt build\debug\WhyCode.exe
```

После этого `WhyCode.exe` можно запускать из папки `build\debug` без настройки `PATH`.

## Частые проблемы

### `qmake: command not found`

Добавьте `E:\Qt\6.4.0\mingw_64\bin` в `PATH` или запускайте команды из **Qt 6.4.0 (MinGW 11.2.0 64-bit)** в меню «Qt».

### `Cannot find file: WhyCode.pro`

Проверьте, что вы находитесь в корне проекта (`E:\VibeWhyCode`), а не в `build` или `src`.

### `ui_mainwindow.h: No such file or directory`

Не запускайте компилятор вручную. Сборка должна идти через `qmake` + `mingw32-make` (или Qt Creator), чтобы uic сгенерировал `ui_*.h` в папке сборки.

### `QtSvg/QSvgRenderer: No such file or directory`

Проект не подключает модуль `svg` в `.pro`, но некоторые файлы включают заголовок `QtSvg/QSvgRenderer` (сам класс не используется). Если в вашей установке Qt нет заголовков QtSvg, удалите неиспользуемый `#include "QtSvg/QSvgRenderer"` из `src/app/qpagebutton.cpp`.

### Ресурсы не находятся (`:/icons/...`, `:/themes/...`)

Проверьте, что файл добавлен в `resources/resources.qrc` или `resources/languages/languages.qrc`, и что путь в коде совпадает с виртуальным путём. После изменения `.qrc` выполните чистую пересборку.

### Ошибка `undefined reference to qInitResources_resources`

Имя в `Q_INIT_RESOURCE(...)` не совпадает с именем `.qrc`. Сейчас используются `resources` и `languages`.

## Проверенная конфигурация

Сборка проекта проверена командой:

```text
Qt 6.4.0 MinGW 64-bit
qmake + mingw32-make
Windows 10/11
```

Результат: `debug\WhyCode.exe` собирается без ошибок. Предупреждения компилятора относятся к неиспользуемым параметрам и устаревшим вызовам Qt (`QMouseEvent::globalPos()`), они не мешают запуску.
