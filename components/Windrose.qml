import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    anchors.fill: parent

    property var model: null
    // actual dynamic values
    property real heading: 0
    property real speed: 0
    property var history: []
    // Called when the model is set
    onModelChanged: {
        if (!model) return;
        heading = model.heading;
        speed = model.speed;
        canvas.requestPaint()
    }
    Connections {
        target: model
        function onHeadingChanged() {
            heading = model.heading
            pushHistory(heading)
            canvas.requestPaint()
            //console.log("Model heading changed:", heading)
        }
        function onSpeedChanged() {
            speed = model.speed
            canvas.requestPaint()
            //console.log("Model speed changed:", speed)
        }
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            // background
            ctx.fillStyle = "#0b0d10";
            ctx.fillRect(0,0,width,height);

            // draw outer ring
            var r = Math.min(width, height) / 2 - 20;
            ctx.translate(width/2, height/2);
            ctx.beginPath();
            ctx.arc(0, 0, r, 0, Math.PI * 2);
            ctx.strokeStyle = "#444";
            ctx.lineWidth = 2;
            ctx.stroke();

            //-----------------------------
            // GRID TICKS & LABELS
            //-----------------------------
            ctx.save();
            ctx.strokeStyle = "#666";
            ctx.fillStyle = "white";
            ctx.font = "16px Arial";
            ctx.textAlign = "center";
            for (var angle = 0; angle < 360; angle += 30) {
                var rad = angle * Math.PI / 180;
                var inner = r - 10;
                var outer = r;
                ctx.beginPath();
                ctx.moveTo(inner * Math.cos(rad), inner * Math.sin(rad));
                ctx.lineTo(outer * Math.cos(rad), outer * Math.sin(rad));
                ctx.stroke();
                // draw text for 0, 90, 180, 270 only
                if (angle % 90 === 0) {
                    var label = angle === 0 ? "E" : angle === 90 ? "N" : angle === 180 ? "W" : "S";
                    ctx.fillText(label, (r + 20) * Math.cos(rad), r * Math.sin(rad) + 5);
                }
            }
            ctx.restore();

            //-----------------------------
            // WIND HISTORY TRAIL
            //-----------------------------
            ctx.save();
            ctx.strokeStyle = "cyan";
            ctx.lineWidth = 3;
            ctx.beginPath();
            var prevX, prevY;
            for (var i = 0; i < history.length; i++) {
                var radi = history[i] * Math.PI / 180;
                var x = (r-20) * Math.cos(radi);
                var y = (r-20) * Math.sin(radi);
                if (i === 0) {
                    ctx.moveTo(x, y);
                } else {
                    var midX = (prevX + x) / 2;
                    var midY = (prevY + y) / 2;
                    ctx.quadraticCurveTo(prevX, prevY, midX, midY);
                }
                prevX = x;
                prevY = y;
            }
            ctx.stroke();
            ctx.restore();

            // draw heading arrow
            ctx.rotate((heading - 90) * Math.PI / 180);   // rotate arrow
            ctx.beginPath();
            ctx.moveTo(0, 0);
            var maxArrow = r;
            var scale = Math.min(speed/10.0, 1.0);
            var arrowLength = maxArrow*scale;
            ctx.lineTo(arrowLength, 0);
            ctx.lineWidth = 4;
            ctx.strokeStyle = "red";
            ctx.stroke();

            // draw arrow head
            ctx.beginPath();
            ctx.moveTo(arrowLength+20,0);
            ctx.lineTo(arrowLength-5,5);
            ctx.lineTo(arrowLength-5,-5);
            ctx.closePath();
            ctx.fillStyle = "orange";
            ctx.fill();

            // Draw a white dot
            ctx.beginPath();
            ctx.arc(0, 0, 5, 0, 2 * Math.PI); // radius = 5px
            ctx.fillStyle = "white";
            ctx.fill();
            ctx.closePath();

            // Example: Draw text that scales with canvas size
            var centerX = r / 2;
            var centerY = r / 2;

            // Calculate font size relative to canvas width or height
            var fontSize = r* 0.05; // 5% of smaller dimension

            ctx.resetTransform(); // Ensure no rotation affects text
            ctx.font = fontSize + "px Arial";
            ctx.fillStyle = "white";
            ctx.textAlign = "center";
            ctx.textBaseline = "middle";

            // Draw text at center
            ctx.fillText("Speed: " + speed.toFixed(1) + " m/s", centerX, centerY);
            var offsetY = fontSize * 1.2; // 1.2 times font size for spacing
            ctx.fillText("Heading: " + heading.toFixed(1) + " deg", centerX, centerY-offsetY);

        }

        Component.onCompleted: requestPaint()
    }
    //---------------------------------
    // UPDATE HISTORY TRAIL EACH TICK
    //---------------------------------
    function pushHistory(h) {
        history.push(h);
        if (history.length > 10) history.shift();   // 0 previous samples visible
        canvas.requestPaint();
    }

    function repaint() {
        canvas.requestPaint();
    }


}
