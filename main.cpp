#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "ConfigManager.h"
#include "DashboardModel.h"
#include "ThrusterModel.h"

int main(int argc, char** argv)
{
    QGuiApplication app(argc, argv);
    qmlRegisterType<DashboardModel>("Dashboard", 1, 0, "DashboardModel");
    qmlRegisterType<ThrusterModel>("Dashboard", 1, 0, "ThrusterModel");
    qmlRegisterType<ConfigManager>("Dashboard", 1, 0, "ConfigManager");

    QQmlApplicationEngine engine;
    // Option 1: instantiate in C++ and expose as context property
    ConfigManager cfg;
    engine.rootContext()->setContextProperty("configManager", &cfg);

    // Create model instances and also expose as context properties so QML can bind by name
    DashboardModel dashboardModel;
    ThrusterModel thrusterModel;
    engine.rootContext()->setContextProperty("dashboardModel", &dashboardModel);
    engine.rootContext()->setContextProperty("thrusterModel", &thrusterModel);

    // Load Dashboard.qml (QRC or file)
   // engine.load(QUrl(QStringLiteral("qrc:/Dashboard.qml"))); // or file path
        QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
            &app, []() { QCoreApplication::exit(-1); },
            Qt::QueuedConnection);
        engine.loadFromModule("ConfigManagerForUI", "Dashboard");

    // Example: load config from a file (replace path with your actual config)
    QString exampleConfigPath = QStringLiteral("C:/NO1DRIVE/PERSONAL/GitHub/QMLProjects/ConfigManagerForUI/config.xml"); // REPLACE with actual XML
    // call loadFromFile from C++ or QML
    cfg.loadFromFile(exampleConfigPath);
    return app.exec();
}

//#include <QGuiApplication>
//#include <QQmlApplicationEngine>


//int main(int argc, char *argv[])
//{
//    QGuiApplication app(argc, argv);

//    QQmlApplicationEngine engine;
//    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
//        &app, []() { QCoreApplication::exit(-1); },
//        Qt::QueuedConnection);
//    engine.loadFromModule("ConfigManagerForUI", "Main");

//    return app.exec();
//}
