
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: root
    anchors.fill: parent

    property var model: null
    property var values: model ? model.heatMap : []
    property int columns: 5
    property int rows: 5

    Canvas {
        id: canvas
         anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();

            var w = width;
            var h = height;

            // Dynamic padding
            var paddingLeft = w * 0.12;
            var paddingBottom = h * 0.12;

            var gridW = w - paddingLeft - 10;
            var gridH = h - paddingBottom - 10;

            var cellW = gridW / columns;
            var cellH = gridH / rows;

            ctx.translate(paddingLeft, 10);

            // Draw heatmap cells
            for (var r = 0; r < rows; r++) {
                for (var c = 0; c < columns; c++) {
                    var idx = r * columns + c;
                    var v = values[idx] ? values[idx] : 0.0;
                    var red = Math.floor(255 * v);
                    var blue = 255 - red;
                    ctx.fillStyle = "rgb(" + red + ", 0, " + blue + ")";
                    ctx.fillRect(c * cellW, r * cellH, cellW, cellH);
                }
            }

            // Axis labels inside safe area
            ctx.fillStyle = "white";
            ctx.font = Math.round(h * 0.04) + "px Arial";
            ctx.textAlign = "center";

            // Y-axis labels
            var angleLabels = ["0°","90°","180°","270°","360°"];
            for (var i = 0; i < rows; i++) {
                var y = (i * cellH) + cellH / 2;
                ctx.fillText(angleLabels[i], -paddingLeft * 0.5, y);
            }

            // X-axis labels
            var dayLabels = ["1d","2d","3d","4d","5d"];
            for (var j = 0; j < columns; j++) {
                var x = (j * cellW) + cellW / 2;
                ctx.fillText(dayLabels[j], x, gridH + paddingBottom * 0.6);
            }
        }
        Component.onCompleted: requestPaint()
    }

    function repaint() { canvas.requestPaint(); }
}
