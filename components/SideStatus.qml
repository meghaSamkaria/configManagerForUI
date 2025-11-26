import QtQuick 2.18
import QtQuick.Controls 2.18

Item {
    id: root;
    anchors.fill: parent
    Rectangle { anchors.fill: parent; color: "#0b0d10"; radius: 6; border.color:"#222" }

    Column { anchors.fill: parent; anchors.margins: 12; spacing: 12
        Text { text: "MODE: SAILING"; color: "#9fb3c6" }
        // simple compass/dial
        Canvas {
            id: dial;
           // anchors.fill: parent
            width: 120; height: 120
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.translate(width/2, height/2);
                var r = 48;
                ctx.beginPath();
                ctx.arc(0,0,r,0,2*Math.PI);
                ctx.fillStyle = "red";
                ctx.fill();
                // heading needle
                var ang = (dashboardModel.heading - 90) * Math.PI/180;
                ctx.beginPath();
                ctx.moveTo(0,0);
                ctx.lineTo(Math.cos(ang)*r, Math.sin(ang)*r);
                ctx.strokeStyle = "#ffa500";
                ctx.lineWidth = 4;
                ctx.stroke();
            }

            Connections {
                target: dashboardModel
                function onHeadingChanged() {
                    dial.requestPaint()
                }
            }

            Component.onCompleted: dial.requestPaint()
        }

        Rectangle { height: 1; color: "#222" }

        Row {
            spacing: 8
            Text { text: "SOG: 20.4 kn"; color: "#cfe" }
            Text { text: "0.0 km"; color: "#6c7" }
        }

    }
}
