
#ifndef THRUSTERMODEL_H
#define THRUSTERMODEL_H


#include <QObject>
#include <QAbstractListModel>

struct ThrusterData {
    QString name;
    double trend;
    double forecast;
    double limit;
    int alarmHours;
};

class ThrusterModel : public QAbstractListModel {
    Q_OBJECT
public:
    enum Roles {
        NameRole = Qt::UserRole + 1,
        TrendRole,
        ForecastRole,
        LimitRole,
        AlarmRole
    };
    explicit ThrusterModel(QObject *parent = nullptr): QAbstractListModel(parent) {
        m_data = {
            {"Pod 1 MWh", 1.2, 2.6, 3.0, 21},
            {"Pod 2 MWh", 0.1, 3.2, 5.0, 0},
            {"Pod 3 MWh", 1.2, 2.6, 3.0, 21},
            {"Pod 4 MWh", 0.1, 3.2, 5.0, 0}
        };
    }
    int rowCount(const QModelIndex &) const override { return m_data.size(); }
    QVariant data(const QModelIndex &index, int role) const override {
        const auto &t = m_data[index.row()];
        switch (role) {
        case NameRole: return t.name;
        case TrendRole: return t.trend;
        case ForecastRole: return t.forecast;
        case LimitRole: return t.limit;
        case AlarmRole: return t.alarmHours;
        }
        return {};
    }
    QHash<int, QByteArray> roleNames() const override {
        return {
            {NameRole, "name"},
            {TrendRole, "trend"},
            {ForecastRole, "forecast"},
            {LimitRole, "limit"},
            {AlarmRole, "alarm"}
        };
    }
private:
    QVector<ThrusterData> m_data;

signals:

};

#endif // THRUSTERMODEL_H




