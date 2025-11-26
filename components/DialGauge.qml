
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: root

    anchors.fill: parent

    // -------- Properties --------
    property var model : null

    property real value: model.dial_value     // current value (ex: 2421)
    property real maxValue: 4000    // max scale
    property string unit: "USD/h"
    property string title: "Actual saving potential VS best heading"
    property color arcColor: "#9d68ff"   // purple
    property color bgArcColor: "#3c3c3c"
    property color textColor: "#333333"  // dark text to show on white bg
    property bool showBackground: false  // enable to see a dark background
//    Connections {
//        target: model
//        function dialValueChanged() {
//            value = model.dial_value;
//            console.log("Model dialValueChanged changed:", dial_value)
//        }
//    }
    // Optional background (set showBackground: true to enable)
    Rectangle {
        visible: showBackground
        anchors.fill: parent
        color: "#1E1E1E"
        radius: 8
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()

            var w = width
            var h = height
           // var radius = Math.min(w, h) / 2 - 20
            var radius = Math.min(w, h) * 0.45;
            var centerX = w / 2
            var centerY = h / 2 + h/9   // shift down for title

            // angle start and end (semi-circle)
            var startAngle = Math.PI*3/4   // 216deg lower left
            var endAngle = Math.PI/4    // -36deg lower right

            //---------------- BACKGROUND ARC -------------
            ctx.beginPath()
            ctx.strokeStyle = bgArcColor
            ctx.lineWidth = 18
            ctx.lineCap = "round"
            ctx.arc(centerX, centerY, radius, startAngle, endAngle, false)
            ctx.stroke()

            //---------------- VALUE ARC -----------------

            var twoPi = Math.PI * 2;

            // Clamp ratio
            var ratio = Math.max(0, Math.min(value / maxValue, 1.0));

            // Normalize end angle for clockwise interpolation
            var endCW = endAngle;
            if (endCW < startAngle)
                endCW += twoPi;

            // Interpolate between start → normalized end (clockwise)
            var currentEnd = startAngle + (endCW - startAngle) * ratio;

            ctx.beginPath();
            ctx.strokeStyle = arcColor;
            ctx.lineWidth = 18;
            ctx.lineCap = "round";
            ctx.arc(centerX, centerY, radius, startAngle, currentEnd, false); // clockwise
            ctx.stroke();


            //---------------- VALUE TEXT ----------------
            ctx.fillStyle = textColor    // <-- make visible
           // ctx.font = "bold 46px Arial"

            ctx.font = "bold " + Math.round(h * 0.12) + "px Arial"; // value text


            ctx.textAlign = "center"
            ctx.textBaseline = "middle"
            ctx.fillText(Math.round(value), centerX, centerY - 5)

            //---------------- UNIT LABEL ----------------
           // ctx.font = "18px Arial"
             ctx.font = Math.round(h * 0.05) + "px Arial"; // unit text
            ctx.fillText(unit, centerX, centerY + 26)
        }

        // Paint when created
        Component.onCompleted: requestPaint()

        // Ensure repaint when key properties change
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    // Simple helper to request a repaint
    function repaint() {
        canvas.requestPaint()
    }

    // Repaint whenever inputs change (without requiring external Connections)
    onValueChanged: canvas.requestPaint()
    onMaxValueChanged: canvas.requestPaint()
    onArcColorChanged: canvas.requestPaint()
    onBgArcColorChanged: canvas.requestPaint()
    onUnitChanged: canvas.requestPaint()
    onTitleChanged: canvas.requestPaint()

    //---------------- TITLE TEXT ----------------
    Text {
        text: title
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 4
        color: "white"     // <-- make visible
       // font.pixelSize: 15
        font.pixelSize: Math.round(parent.height * 0.05)
      //  wrapMode: Text.WordWrap
        width: parent.width - 16
        horizontalAlignment: Text.AlignHCenter
    }
}
