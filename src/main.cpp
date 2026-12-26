#include "catalog.h"
#include <QGuiApplication>
#include <QCoreApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QIcon>
#include <QTextStream>
#include <QTemporaryDir>
int main(int argc,char **argv){
    if(argc==2 && QByteArray(argv[1])=="--version"){QTextStream(stdout)<<"pemoji 0.1.0\n";return 0;}
    if(argc==2 && QByteArray(argv[1])=="--help"){QTextStream(stdout)<<"PEmoji 0.1.0 — seletor local de emojis\nUso: pemoji [--help|--version|--self-test]\n";return 0;}
    if(argc==2 && QByteArray(argv[1])=="--self-test"){
        QCoreApplication app(argc,argv);QTemporaryDir temp;if(!temp.isValid())return 1;
        QSettings::setDefaultFormat(QSettings::IniFormat);QSettings::setPath(QSettings::IniFormat,QSettings::UserScope,temp.path());
        Catalog c;bool ok=c.count()>200 && !c.search("coracao","all").isEmpty() && !c.search("heart","all").isEmpty() && c.search("zzzzzz","all").isEmpty();
        c.toggleFavorite(QString::fromUtf8("😀"));ok=ok&&c.isFavorite(QString::fromUtf8("😀"))&&c.search("","favorites").size()==1;
        c.toggleFavorite(QString::fromUtf8("😀"));ok=ok&&c.search("","favorites").isEmpty();c.setHistoryEnabled(false);ok=ok&&!c.historyEnabled()&&c.search("","recent").isEmpty();
        QTextStream(stdout)<<(ok?"PASS\n":"FAIL\n");return ok?0:1;
    }
    if(argc!=1){QTextStream(stderr)<<"Opção desconhecida. Use --help.\n";return 2;}
    QGuiApplication app(argc,argv);app.setOrganizationName("Perspicio");app.setApplicationName("PEmoji");app.setApplicationVersion("0.1.0");app.setDesktopFileName("pemoji");app.setWindowIcon(QIcon(":/data/pemoji.svg"));
    QQuickStyle::setStyle("Basic");Catalog catalog;if(!catalog.valid())return 1;
    QQmlApplicationEngine engine;engine.rootContext()->setContextProperty("catalog",&catalog);
    engine.load(QUrl("qrc:/qml/Main.qml"));if(engine.rootObjects().isEmpty())return 1;return app.exec();
}
