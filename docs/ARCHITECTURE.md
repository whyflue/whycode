# Архитектура WhyCode

Документ описывает, как устроен проект после реорганизации: слои, ключевые классы, потоки данных и ресурсы.

## Общая схема

```text
main.cpp
  └── MainWindow (QMainWindow)
        ├── QCodePage (редактор)
        │     └── QCodeEditor (QTextEdit)
        │           ├── QLineNumberArea
        │           ├── QFramedTextAttribute
        │           ├── QStyleSyntaxHighlighter
        │           │     ├── QCXXHighlighter
        │           │     ├── QGLSLHighlighter
        │           │     ├── QXMLHighlighter
        │           │     ├── QJSONHighlighter
        │           │     ├── QLuaHighlighter
        │           │     └── QPythonHighlighter
        │           └── QCompleter
        │                 ├── QGLSLCompleter
        │                 ├── QLuaCompleter
        │                 └── QPythonCompleter
        ├── QSettingsPage (настройки)
        │     └── QCodeEditor (preview)
        ├── QExplorer (дерево файлов)
        ├── QTitleText (заголовок и кнопки окна)
        ├── QPageButton (кнопки бокового меню)
        └── QSideMenuSwitcher (переключатель меню)
```

## Слои

### 1. Приложение (`src/app`)

| Класс | Файлы | Назначение |
|-------|-------|------------|
| `MainWindow` | `mainwindow.h/.cpp/.ui` | Главное окно: собирает страницы, боковое меню, заголовок, проводник; связывает сигналы и слоты. |
| `QCodePage` | `qcodepage.h/.cpp/.ui` | Страница редактора: создаёт `QCodeEditor`, хранит списки подсветок, комплитеров и стилей, загружает примеры кода. |
| `QSettingsPage` | `qsettingspage.h/.cpp/.ui` | Страница настроек: шрифт, размер, перенос строк, табы, скобки, тема, заголовок. |
| `QExplorer` | `qexplorer.h/.cpp` | Обёртка над `QFileSystemModel` + `QTreeView` для проводника. |
| `QPageButton` | `qpagebutton.h/.cpp` | Кнопка бокового меню с иконкой и текстом. |
| `QSideMenuSwitcher` | `qsidemenuswitcher.h/.cpp` | Две кнопки-переключателя состояния бокового меню. |
| `QTitleText` | `qtitletext.h/.cpp` | Кастомный заголовок с кнопками свернуть/развернуть/закрыть и перетаскиванием окна. |

`MainWindow` создаёт `QCodePage` и `QSettingsPage` программно и добавляет их в `QStackedWidget` (`ui->pages`). Переключение страниц выполняют слоты `codepagebutton_clicked()` и `settingsbutton_clicked()`.

### 2. Ядро редактора (`src/editor`)

| Класс | Назначение |
|-------|------------|
| `QCodeEditor` | Наследник `QTextEdit`. Добавляет номера строк, подсветку текущей строки и парных скобок, автоотступы, замену табов, автозакрытие скобок, поиск выделенного слова, popup автодополнения. |
| `QLineNumberArea` | Отдельный виджет слева от редактора, рисует номера строк. |
| `QFramedTextAttribute` | Кастомный текстовый объект для рамки вокруг найденных совпадений выделенного слова. |
| `QSyntaxStyle` | Парсер XML-темы: цвета фона/текста, шрифт, подчёркивание. Статические методы `defaultStyle()`, `defaultLight()`, `psichoStyle()`. |
| `QStyleSyntaxHighlighter` | Базовый класс подсветки, хранит `QSyntaxStyle`. |
| `QLanguage` | Парсер XML-описания языка: группы ключевых слов (`Keywords`, `Types`, `Functions` и т. п.). |
| `QHighlightRule` | Структура «регулярное выражение + имя формата». |
| `QHighlightBlockRule` | Структура для многострочных конструкций (комментарии, строки). |

`QCodeEditor::setHighlighter()` отвязывает старый highlighter от документа и привязывает новый. `setSyntaxStyle()` обновляет палитру редактора и перерисовывает подсветку.

### 3. Подсветка (`src/highlighters`)

Каждый highlighter наследует `QStyleSyntaxHighlighter` и реализует `highlightBlock(const QString&)`.

- `QCXXHighlighter` — C++: ключевые слова из `cpp.xml`, числа, строки, `#include`, функции, комментарии.
- `QGLSLHighlighter` — GLSL: ключевые слова из `glsl.xml`, числа, `#include`, функции, комментарии.
- `QXMLHighlighter` — XML: элементы, атрибуты, значения, комментарии.
- `QJSONHighlighter` — JSON: ключи, строки, числа, `true/false/null`.
- `QLuaHighlighter` — Lua: ключевые слова из `lua.xml`, функции, числа, строки, многострочные комментарии и строки.
- `QPythonHighlighter` — Python: ключевые слова из `python.xml`, функции, строки, комментарии, многострочные строки.

### 4. Автодополнение (`src/completers`)

`QGLSLCompleter`, `QLuaCompleter`, `QPythonCompleter` читают тот же XML-файл языка через `QLanguage` и создают `QCompleter` со списком слов. `QCodeEditor` показывает popup по `Ctrl+Space` и вставляет выбранное слово.

## Потоки данных

### Загрузка файла из проводника

1. Пользователь нажимает **Open** в боковом меню.
2. `MainWindow::OpenFile()` открывает `QFileDialog::getExistingDirectory()`.
3. Путь передаётся в `QFileSystemModel::setRootPath()` и `QTreeView::setRootIndex()`.
4. Двойной клик по файлу вызывает `MainWindow::on_fileexplorerDoubleClicked()`.
5. Файл читается, текст попадает в `QCodePage::m_codeEditor`, путь — в `pathLine`.
6. По расширению выбирается highlighter:
   - `json` → JSON;
   - `cpp`, `hpp`, `h` → C++;
   - `xml`, `ui` → XML;
   - `glsl` → GLSL.

### Применение настроек

1. Пользователь меняет поля на `QSettingsPage` и нажимает **Apply**.
2. `MainWindow::applysettings()` вызывает `QSettingsPage::getSettingsValues()`.
3. Значения читаются из виджетов: шрифт, размер, перенос строк, таб, скобки, тема, заголовок.
4. `MainWindow` применяет их к `QCodePage::m_codeEditor` и к preview-редактору настроек.

### Подсветка

1. `QCodeEditor` получает `QStyleSyntaxHighlighter` через `setHighlighter()`.
2. Highlighter читает ключевые слова из `:/languages/<lang>.xml` через `QLanguage`.
3. При отрисовке блока highlighter вызывает `QSyntaxStyle::getFormat("<имя>")` и `setFormat()`.
4. `QSyntaxStyle` загружает тему из `:/themes/<theme>.xml`.

## Ресурсы

Физически ресурсы лежат в `resources/`, виртуальные пути задаются двумя `.qrc`:

| Файл | Префикс | Виртуальные пути |
|------|---------|------------------|
| `resources/resources.qrc` | `/` | `:/icons/...`, `:/fonts/...`, `:/themes/...`, `:/samples/...`, `:/styles/...` |
| `resources/languages/languages.qrc` | `/languages` | `:/languages/cpp.xml`, `:/languages/glsl.xml`, `:/languages/lua.xml`, `:/languages/python.xml` |

Важно: имена `Q_INIT_RESOURCE(resources)` и `Q_INIT_RESOURCE(languages)` должны совпадать с именами `.qrc` (без расширения). Если переименовать `.qrc`, нужно обновить все вызовы `Q_INIT_RESOURCE`.

## Что считается legacy

В `legacy/` лежат файлы, которые не участвуют в сборке:

- `qtitlebar.*` — старый заголовок окна, полностью закомментирован.
- `wcodeeditor.*` — экспериментальный редактор на `QPlainTextEdit`.
- `secondwindow.*` — неполное второе окно без `.ui`.
- `testbutton.*` — ранний прототип `QPageButton`.
- `qhighlightblockrule.cpp` — пустая заглушка, структура полностью определена в заголовке.
- `ui/q_settingspage.ui`, `ui/qexplorer.ui`, `ui/qpagebutton.ui` — неиспользуемые `.ui`.

Эти файлы сохранены для истории. В сборку они не входят.

## Известные ограничения

- **Run** сохраняет файл, но не запускает его.
- Кнопка открытия внутри `QCodePage` не подключена; используется проводник главного окна.
- Светлая тема подключена частично.
- `QSettingsPage::initData()` пытается загрузить `:/themes/drakula.xml`, которого нет; вызов молча завершается.
- Проводник не обновляет подсветку для Lua/Python по расширению.
- Нет автотестов; проверка выполняется сборкой и ручным запуском.
