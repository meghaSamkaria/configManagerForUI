import QtQuick
import QtQuick.Layouts

Item {
    id:root
    Layout.fillWidth: true
    Layout.fillHeight: true

    property var model: null
    property var values: model.barValues
    property var trend: []
    property var xLabels: []
    property int maxValue : 10
        Connections {
            target: model
            function barValuesChanged() {
                canvas.requestPaint();
                console.log("Model dialValueChanged changed:", dial_value)
            }
        }

    ColumnLayout {
        anchors.fill: parent
        spacing: 6
        //----------------------------------
        // HEADER + LEGEND
        //----------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 20
//            Text {
//                //text: root.title
//                color: "white"
//                font.pixelSize: 18
//                Layout.alignment: Qt.AlignLeft
//            }
            Rectangle { width: 14; height: 14; radius: 2; color: "#2d9bf0" }
            Text { text: "Power [MWh] forecast @ planned heading"; font.pixelSize: 14; color: "white" }
            Rectangle { width: 14; height: 4; radius: 2; color: "red" }
            Text { text: "Power [MWh] @ best heading"; font.pixelSize: 14; color: "white" }
        }


        Canvas {
            id: canvas
            Layout.fillWidth: true
            Layout.fillHeight: true
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var w = width
                var h = height
                var marginLeft = 40
                var marginBottom = 40
                var chartW = w - marginLeft - 10
                var chartH = h - marginBottom - 10
                //----------------------------------
                // Draw background
                //----------------------------------
                ctx.fillStyle = "#0d1014"
                ctx.fillRect(0,0,w,h)
                //----------------------------------
                // Y GRID LINES + LABELS
                //----------------------------------
                ctx.strokeStyle = "#333"
                ctx.fillStyle = "#999"
                ctx.font = "14px Arial"
                ctx.textAlign = "right"
                for (var g=0; g<=maxValue; g+=1) {
                    var gy = chartH - (g/maxValue)*chartH + 10
                    ctx.beginPath()
                    ctx.moveTo(marginLeft, gy)
                    ctx.lineTo(w-5, gy)
                    ctx.stroke()
                    ctx.fillText(g.toString(), marginLeft-6, gy+5)
                }
                //----------------------------------
                // BARS
                //----------------------------------
                var barCount = values.length
                var barW = chartW / barCount
                for (var i=0; i<barCount; i++) {
                    var v = values[i] ? values[i] : 0
                    var barH = (v / maxValue) * chartH
                    ctx.fillStyle = "#2d9bf0"       // blue bars
                    ctx.fillRect(marginLeft + i*barW + 1, chartH - barH + 10, barW-4, barH)
                }
                //----------------------------------
                // TREND LINE (RED)
                //----------------------------------
                if (trend.length > 1) {
                    ctx.strokeStyle = "red"
                    ctx.lineWidth = 2
                    ctx.beginPath()
                    for (var j=0; j<trend.length; j++) {
                        var bv = trend[j]
                        var ly = chartH - (bv / maxValue) * chartH + 10
                        var lx = marginLeft + j*barW + barW/2
                        if (j === 0) ctx.moveTo(lx, ly)
                        else ctx.lineTo(lx, ly)
                    }
                    ctx.stroke()
                }
                //----------------------------------
                // X LABELS
                //----------------------------------
                ctx.fillStyle = "white"
                ctx.textAlign = "center"
                for (var k=0; k<xLabels.length; k++) {
                    var tx = marginLeft + k*barW*3.5 + barW/2
                    ctx.fillText(xLabels[k], tx, h-10)
                }
            }
            Component.onCompleted: requestPaint()
        }
    }
    function repaint() { canvas.requestPaint() }
    onValuesChanged: canvas.requestPaint()
}
