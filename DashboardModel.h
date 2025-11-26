
#ifndef DASHBOARDMODEL_H
#define DASHBOARDMODEL_H

#include <QObject>
#include <QVariantList>
#include <QTimer>


class DashboardModel : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList windData READ windData NOTIFY windDataChanged)
    Q_PROPERTY(QVariantList barValues READ barValues NOTIFY barValuesChanged)
    Q_PROPERTY(QVariantList heatMap READ heatMap NOTIFY heatMapChanged)
    Q_PROPERTY(double heading READ heading NOTIFY headingChanged)
    Q_PROPERTY(double speed READ speed NOTIFY speedChanged)
    Q_PROPERTY(int dial_value READ dial_value NOTIFY dialValueChanged)

public:
    explicit DashboardModel(QObject *parent = nullptr);

    QVariantList windData() const { return m_windData; }
    QVariantList barValues() const { return m_barValues; }
    QVariantList heatMap() const { return m_heatMap; }
    double heading() const { return m_heading; }
    double speed() const {return m_speed; }
    int dial_value() const {return m_dialValue; }

signals:
    void windDataChanged();
    void barValuesChanged();
    void heatMapChanged();
    void headingChanged();
    void speedChanged();
    void dialValueChanged();

public slots:
    void update(); // simulate updates

private:
    QVariantList m_windData; // list of { "angle":..., "speed": ... }
    QVariantList m_barValues;
    QVariantList m_heatMap; // linearized grid
    double m_heading;
    double m_speed;
    QTimer m_timer;
    int m_dialValue;

};

#endif // DASHBOARDMODEL_H
