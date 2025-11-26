import QtQuick
import QtQuick.Controls
import QtQuick.Layouts


RowLayout {
   id: row

   Layout.fillWidth: true
   Layout.fillHeight: true

   spacing: 10
  // height: 40
   property string name: ""
   property real trend: 0
   property real limit: 0
   property real alarm: 0
   CheckBox { checked: true; Layout.preferredWidth: 40 }
   Label { text: name; color : "white"; Layout.fillWidth: true  }
   Label {
       text: (trend > 0 ? "▲ " : "▼ ") + trend.toFixed(1)
       color: trend > 0 ? "orange" : "lightgreen"
       //Layout.fillWidth: true
       Layout.preferredWidth: 80
   }
   Rectangle {
      // Layout.fillWidth: true
       Layout.preferredWidth: 80
       height: 10
       radius: 5
       color: "gray"
   }
   Label { text: limit; color : "white"; Layout.fillWidth: true  }
   Label {
       text: alarm > 0 ? alarm + " h" : "-"
       color: alarm > 0 ? "orange" : "lightgray"
      Layout.fillWidth: true
   }
   Button { text: "🔍"; Layout.fillWidth: true  }
}
