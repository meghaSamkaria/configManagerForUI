import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
   id: root

    anchors.fill: parent
   property var model: null
   ColumnLayout {
       Layout.fillWidth: true
       Layout.fillHeight: true

       spacing: 10
       Label {
           text: "Thruster Forecast"
           color: "white"
           font.pixelSize: 24
           Layout.alignment: Qt.AlignHCenter // centers horizontally
           Layout.fillWidth: true

       }
       Repeater {
           model: [
               { "name": "Pod 1 MWh", "trend": 1.2, "limit": 3, "alarm": 21 },
               { "name": "Pod 2 MWh", "trend": 0.1, "limit": 5, "alarm": 0 },
               { "name": "Pod 3 MWh", "trend": 1.2, "limit": 3, "alarm": 21 },
               { "name": "Pod 4 MWh", "trend": 0.1, "limit": 5, "alarm": 0 }
           ]
           delegate: ThrusterRow {
               width: parent.width
               name: modelData.name
               trend: modelData.trend
               limit: modelData.limit
               alarm: modelData.alarm
           }
       }
   }
}
