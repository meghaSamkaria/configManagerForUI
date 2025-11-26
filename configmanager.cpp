
#include "configmanager.h"
#include <QFile>
#include <QDomDocument>
#include <QSettings>

ConfigManager::ConfigManager(QObject *parent)
    : QObject{parent}
{

}

bool ConfigManager::loadFromFile(const QString &path)
{
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly)) {
        emit loadFailed(QStringLiteral("Cannot open config %1").arg(path));
        return false;
    }
    QByteArray bytes = f.readAll();
    return parseXml(bytes);
}

bool ConfigManager::parseXml(const QByteArray &data)
{
    QDomDocument doc;
    QString errorMsg;
    int errLine = 0, errCol = 0;
    if (!doc.setContent(data, &errorMsg, &errLine, &errCol)) {
        emit loadFailed(QStringLiteral("XML parse error: %1 @%2:%3").arg(errorMsg).arg(errLine).arg(errCol));
        return false;
    }
    QDomElement root = doc.documentElement();
    if (root.tagName() != "Dashboard") {
        emit loadFailed("Root element must be <Dashboard>");
        return false;
    }
    QVariantList list;
    QDomNodeList nodes = root.elementsByTagName("Component");
    for (int i = 0; i < nodes.count(); ++i) {
        QDomElement e = nodes.at(i).toElement();
        QVariantMap entry;
        entry["type"] = e.attribute("type");
        entry["qml"] = e.attribute("qml");
        entry["row"] = e.attribute("row").toInt();
        entry["column"] = e.attribute("column").toInt();
        entry["rowSpan"] = e.attribute("rowSpan", "1").toInt();
        entry["columnSpan"] = e.attribute("columnSpan", "1").toInt();
        // read properties
        QVariantMap props;
        QDomNodeList propsNodes = e.elementsByTagName("Property");
        for (int p = 0; p < propsNodes.count(); ++p) {
            QDomElement pe = propsNodes.at(p).toElement();
            props[pe.attribute("name")] = pe.attribute("value");
        }
        entry["props"] = props;
        list << entry;
    }
    m_components = list;
    emit componentsChanged();
    return true;
}

bool ConfigManager::loadFromIni(const QString &path)
{
    QSettings s(path, QSettings::IniFormat);
    // find keys that begin with "Component"
    QStringList groups = s.childGroups();
    QVariantList list;
    for (auto &g : groups) {
        if (g.startsWith("Component")) {
            s.beginGroup(g);
            QVariantMap entry;
            entry["type"] = s.value("type").toString();
            entry["qml"] = s.value("qml").toString();
            entry["row"] = s.value("row", 0).toInt();
            entry["column"] = s.value("column", 0).toInt();
            entry["rowSpan"] = s.value("rowSpan", 1).toInt();
            entry["columnSpan"] = s.value("columnSpan", 1).toInt();
            QVariantMap props;
            foreach (QString key, s.childKeys()) {
                if (!QStringList{"type","qml","row","column","rowSpan","columnSpan"}.contains(key)) {
                    props[key] = s.value(key);
                }
            }
            entry["props"] = props;
            list << entry;
            s.endGroup();
        }
    }
    m_components = list;
    emit componentsChanged();
    return true;
}
