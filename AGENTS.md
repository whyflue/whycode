# AGENTS.md

This file is the entry point for AI coding agents working on WhyCode. Read it before changing the project. For a deeper description, see `docs/ARCHITECTURE.md`.

## What this project is

WhyCode is a Qt 6 Widgets code editor written in C++17. It is a school project (10th grade) with a custom frameless UI, syntax highlighting, completion, a file explorer, and a settings page.

- Build system: qmake (`WhyCode.pro`), not CMake.
- Qt modules: `core`, `gui`, `widgets`.
- Main entry point: `src/main.cpp`.
- Target name: `WhyCode`.

## Build and verify

Tested configuration: Qt 6.4.0 MinGW 64-bit on Windows.

```powershell
$env:PATH = "E:\Qt\6.4.0\mingw_64\bin;E:\Qt\Tools\mingw1120_64\bin;$env:PATH"
New-Item -ItemType Directory -Force build | Out-Null
Set-Location build
qmake ..\WhyCode.pro -spec win32-g++
mingw32-make -j4
```

Expected output: `debug\WhyCode.exe` (or `release\WhyCode.exe` with `CONFIG+=release`).

VS Code users can use the committed `.vscode/tasks.json` (`Ctrl+Shift+B`) and `.vscode/launch.json` (`F5`); they run the same qmake/make commands and put the build in `build/`.

Do not commit build output. `build/`, `build-*/`, `debug/`, `release/`, `*.pro.user`, and Makefiles are ignored.

## Source layout

| Path | Responsibility |
|------|----------------|
| `src/app/` | Main window, code page, settings page, explorer, side menu, custom buttons |
| `src/editor/` | `QCodeEditor`, line numbers, syntax style parser, language file parser, text frame attribute |
| `src/highlighters/` | One highlighter per language: C++, GLSL, XML, JSON, Lua, Python |
| `src/completers/` | GLSL, Lua, Python completers |
| `resources/` | Icons, fonts, themes, language descriptions, code samples, QSS |
| `legacy/` | Unused or experimental files; **not compiled** and not part of the build |
| `docs/` | Architecture, build instructions, screenshots |

The `.pro` file adds `src/app`, `src/editor`, `src/highlighters`, and `src/completers` to `INCLUDEPATH`. This is why source files can keep short includes such as `#include "qcodeeditor.h"`.

## Resource paths

Resources are compiled from two `.qrc` files:

- `resources/resources.qrc` — icons, fonts, themes, samples, styles.
- `resources/languages/languages.qrc` — language keyword lists.

Use these virtual paths:

| Kind | Path |
|------|------|
| Icons | `:/icons/<name>` |
| Fonts | `:/fonts/<name>` |
| Syntax themes | `:/themes/<name>.xml` |
| Code samples | `:/samples/<name>` |
| Application styles | `:/styles/<name>` |
| Language descriptions | `:/languages/<name>.xml` |

When adding a resource, add it to the matching `.qrc` file. Do not use old paths such as `:/resources/gui/...` or `:resources/...`.

`Q_INIT_RESOURCE` names must match the `.qrc` base names:

- `Q_INIT_RESOURCE(resources)` for the application resources.
- `Q_INIT_RESOURCE(languages)` for language descriptions.

## Architecture in one paragraph

`MainWindow` owns a `QCodePage` (editor page), a `QSettingsPage`, and a `QExplorer`. `QCodePage` creates a `QCodeEditor`, loads sample code, and owns the lists of highlighters, completers, and styles. `QCodeEditor` is a `QTextEdit` subclass that adds line numbers, current-line highlighting, matching-parenthesis highlighting, auto-indentation, tab replacement, auto-parentheses, and a `QCompleter` popup. Highlighters inherit `QStyleSyntaxHighlighter`; they read keyword lists through `QLanguage` and colors through `QSyntaxStyle`. `QSyntaxStyle` parses XML theme files. The settings page reads widgets and `MainWindow::applysettings()` applies the values to the editor.

## Conventions

- Keep `.h`/`.cpp` pairs together in the same `src/` subfolder.
- When adding a `.cpp` or `.h`, add it to `SOURCES` or `HEADERS` in `WhyCode.pro`.
- When adding a `.ui`, put it next to its class and add it to `FORMS`.
- Prefer existing naming: classes start with `Q` (`QCodeEditor`, `QCXXHighlighter`), files use the lowercase class name.
- Keep user-facing strings in English unless the surrounding code is already localized.
- Do not edit files in `legacy/` unless the task explicitly asks to restore them.
- Do not introduce a second build system without a clear request; qmake is the supported build.

## Adding a language

1. Add `resources/languages/<lang>.xml` with `<language>` / keyword groups. Follow `cpp.xml` or `python.xml`.
2. Add the file to `resources/languages/languages.qrc`.
3. Add a highlighter in `src/highlighters/` by subclassing `QStyleSyntaxHighlighter` and loading `:/languages/<lang>.xml`.
4. If completion is needed, add a completer in `src/completers/` using `QLanguage` and `QCompleter`.
5. Register the highlighter/completer in `QCodePage::initData()` (and, if needed, `QSettingsPage::initData()`).
6. Add the `.cpp`/`.h` to `WhyCode.pro`.
7. Add a sample file in `resources/samples/` and register it in `QCodePage::initData()` if it should appear in the sample list.

## Known issues / gotchas

- `QCodePage`'s own Open button is not connected; the main window's explorer is the supported way to open files.
- The **Run** button calls `SaveFile()`; it does not launch an external process.
- `QSettingsPage::initData()` tries to load `:/themes/drakula.xml`, which does not exist. The call fails silently.
- The light theme is only partially wired.
- Explorer syntax detection covers `json`, `cpp`/`hpp`/`h`, `xml`/`ui`, and `glsl`; Lua/Python are not auto-detected by extension.
- `src/editor/qcodeeditor.cpp` used to contain `#pragma once`; it was removed. Do not add it back to `.cpp` files.
- `qsettingspage.ui` is the active settings UI. `legacy/ui/q_settingspage.ui` is an old unused design.
- `qexplorer.ui` and `qpagebutton.ui` are unused legacy files; those widgets are built in code.

## Verification checklist

Before finishing a change:

1. `qmake` + `mingw32-make` succeeds with no errors.
2. New resources appear in the generated `qrc_*.cpp` under the expected virtual path.
3. The app starts (`debug\WhyCode.exe`) and the changed screen is reachable.
4. No files under `build/`, `debug/`, or `release/` are added to Git.
