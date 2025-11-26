#ifndef CONFIGMANAGER_H
#define CONFIGMANAGER_H

#include <QObject>

class ConfigManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList components READ components NOTIFY componentsChanged)
public:
    explicit ConfigManager(QObject *parent = nullptr);
    QVariantList components() const { return m_components; }
    Q_INVOKABLE bool loadFromFile(const QString &path); // call from main or QML
    Q_INVOKABLE bool loadFromIni(const QString &path);

signals:
    void componentsChanged();
    void loadFailed(const QString &reason);
private:
    QVariantList m_components; // each item is QVariantMap with keys: type, qml, row, column, rowSpan, columnSpan, props (QVariantMap)
    bool parseXml(const QByteArray &data);

};

#endif // CONFIGMANAGER_H

