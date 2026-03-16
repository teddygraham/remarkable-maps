#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

#include "tilecache.h"
#include "mapmath.h"
#include "bookmarkmodel.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName("RemarkableMaps");
    app.setOrganizationName("RemarkableMaps");

    QQmlApplicationEngine engine;

    TileCache tileCache;
    MapMath mapMath;
    BookmarkModel bookmarkModel;

    // Connect bookmark navigation to be handled in QML
    engine.rootContext()->setContextProperty("tileCache", &tileCache);
    engine.rootContext()->setContextProperty("mapMath", &mapMath);
    engine.rootContext()->setContextProperty("bookmarkModel", &bookmarkModel);

    // Try loading from QRC first, fall back to filesystem
    const QUrl qrcUrl(QStringLiteral("qrc:/qml/qml/Main.qml"));
    const QUrl fileUrl(QUrl::fromLocalFile(
        QGuiApplication::applicationDirPath() + "/qml/Main.qml"));

    // Check if QRC resource exists
    engine.load(qrcUrl);
    if (engine.rootObjects().isEmpty()) {
        engine.load(fileUrl);
    }

    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
