QT += core gui widgets

CONFIG += c++17

TARGET = WhyCode
TEMPLATE = app

# Source code is grouped by responsibility. These include paths keep the
# existing short includes (for example, #include "qcodeeditor.h") working.
INCLUDEPATH += \
    $$PWD/src/app \
    $$PWD/src/editor \
    $$PWD/src/highlighters \
    $$PWD/src/completers

SOURCES += \
    src/main.cpp \
    src/app/mainwindow.cpp \
    src/app/qcodepage.cpp \
    src/app/qexplorer.cpp \
    src/app/qpagebutton.cpp \
    src/app/qsettingspage.cpp \
    src/app/qsidemenuswitcher.cpp \
    src/app/qtitletext.cpp \
    src/editor/qcodeeditor.cpp \
    src/editor/qframedtextattribute.cpp \
    src/editor/qlanguage.cpp \
    src/editor/qlinenumberarea.cpp \
    src/editor/qstylesyntaxhighlighter.cpp \
    src/editor/qsyntaxstyle.cpp \
    src/highlighters/qcxxhighlighter.cpp \
    src/highlighters/qglslhighlighter.cpp \
    src/highlighters/qjsonhighlighter.cpp \
    src/highlighters/qluahighlighter.cpp \
    src/highlighters/qpythonhighlighter.cpp \
    src/highlighters/qxmlhighlighter.cpp \
    src/completers/qglslcompleter.cpp \
    src/completers/qluacompleter.cpp \
    src/completers/qpythoncompleter.cpp

HEADERS += \
    src/app/mainwindow.h \
    src/app/qcodepage.h \
    src/app/qexplorer.h \
    src/app/qpagebutton.h \
    src/app/qsettingspage.h \
    src/app/qsidemenuswitcher.h \
    src/app/qtitletext.h \
    src/editor/qcodeeditor.h \
    src/editor/qframedtextattribute.h \
    src/editor/qhighlightblockrule.h \
    src/editor/qhighlightrule.h \
    src/editor/qlanguage.h \
    src/editor/qlinenumberarea.h \
    src/editor/qstylesyntaxhighlighter.h \
    src/editor/qsyntaxstyle.h \
    src/highlighters/qcxxhighlighter.h \
    src/highlighters/qglslhighlighter.h \
    src/highlighters/qjsonhighlighter.h \
    src/highlighters/qluahighlighter.h \
    src/highlighters/qpythonhighlighter.h \
    src/highlighters/qxmlhighlighter.h \
    src/completers/qglslcompleter.h \
    src/completers/qluacompleter.h \
    src/completers/qpythoncompleter.h

FORMS += \
    src/app/mainwindow.ui \
    src/app/qcodepage.ui \
    src/app/qsettingspage.ui

RESOURCES += \
    resources/resources.qrc \
    resources/languages/languages.qrc

DISTFILES += \
    README.md \
    AGENTS.md \
    docs/ARCHITECTURE.md \
    docs/BUILD.md

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target
