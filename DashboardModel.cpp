#include "DashboardModel.h"
#include <QtMath>
#include <QRandomGenerator>
#include <QTimer>

DashboardModel::DashboardModel(QObject *parent)
    : QObject(parent),
    m_heading(295.0)
{
    // seed sample data (8 directions)
    for (int i = 0; i < 8; ++i) {
        QVariantMap p;
        p["angle"] = i * 45;
        // floating speed in range [0.0, 6.0)
        p["speed"] = QRandomGenerator::global()->generateDouble() * 6.0;
        m_windData.append(p);
    }

    // 48 bar values, integers between 50 and 200 inclusive
    for (int i = 0; i < 48; ++i) {
        int v = QRandomGenerator::global()->bounded(0,10); // min inclusive, max exclusive -> 50..200
        m_barValues.append(v);
    }

    // heatmap: 7 x 10 grid -> 70 values in [0.0, 1.0)
    for (int i = 0; i < 70; ++i) {
        m_heatMap.append(QRandomGenerator::global()->generateDouble());
    }

    // timer to simulate updates
    connect(&m_timer, &QTimer::timeout, this, &DashboardModel::update);
    m_timer.start(2500);

}

void DashboardModel::update()
{

    // bar values jitter: add random delta in [-5.0, +5.0)
    for (int i = 0; i < m_barValues.size(); ++i) {
        double val = m_barValues[i].toDouble();
        double delta = (QRandomGenerator::global()->generateDouble() * 10.0)-5.0; // [-5, +5)
        val += delta;
        if (val < 0.0) val = 0.0;
        m_barValues[i] = val;
    }
    emit barValuesChanged();

    // heatmap random walk: add random delta in [-0.08, +0.09)
    for (int i = 0; i < m_heatMap.size(); ++i) {
        double val = m_heatMap[i].toDouble();
        double delta = (QRandomGenerator::global()->generateDouble() * 0.17) - 0.08; // [-0.08, +0.09)
        val += delta;
        if (val < 0.0) val = 0.0;
        if (val > 1.0) val = 1.0;
        m_heatMap[i] = val;
    }
    emit heatMapChanged();

    m_heading = QRandomGenerator::global()->bounded(360.0);
    emit headingChanged();

    m_speed = QRandomGenerator::global()->bounded(10.0);
    emit speedChanged();

    m_dialValue = QRandomGenerator::global()->bounded(4000);
    emit dialValueChanged();
}




