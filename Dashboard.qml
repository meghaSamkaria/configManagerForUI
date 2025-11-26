import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Dashboard 1.0

ApplicationWindow {
    id: root
    width: 1600
    height: 900
    visible: true
    color: "#0b0d10"
    // the grid is sized based on config
    GridLayout {
        id: grid
        anchors.fill: parent
        anchors.margins: 5
        rowSpacing: 12
        columnSpacing: 12

        function rebuild() {
            // clear old children
            for (var i = grid.children.length - 1; i >= 0; --i) {
                var c = grid.children[i];
                // keep configManager and other helper objects
                if (c === grid) continue;
                c.destroy();
            }
            var comps = configManager.components;
            console.log("Rebuild invoked. Number of components in config", comps.length);
            for (var j = 0; j < comps.length; ++j) {
                var desc = comps[j];
                var qmlPath = desc.qml; // e.g. "components/WindRose.qml"
                var loader = Qt.createQmlObject('import QtQuick; Loader { asynchronous: true }',
                                                grid, "dynamicLoader" + j);

                loader.Layout.row = desc.row;
                loader.Layout.column = desc.column;
                loader.Layout.rowSpan = desc.rowSpan ? desc.rowSpan : 1;
                loader.Layout.columnSpan = desc.columnSpan ? desc.columnSpan : 1;
                loader.source = qmlPath;
                loader.Layout.fillWidth = true;
                loader.Layout.fillHeight = true;

                (function(loader, desc) {
                    loader.onLoaded.connect(function() {
                       console.log("Loaded component:", loader.source)
                       if (!loader.item) return
                       loader.item.anchors.fill = loader;
                       var props = desc.props || {};
                       for (var key in props) {
                           if (key === "model") continue
                           try { loader.item[key] = props[key] }
                           catch(e) { console.log("set prop failed", key, e) }
                       }
                       if (props.model) {
                           if (loader.item.hasOwnProperty("model")) {
                              // var resolvedModel = Qt.binding(function() { return eval(props.model) })
                               //loader.item.model = resolvedModel
                               var resolvedModel = eval(props.model)
                               loader.item.model = resolvedModel
                               console.log("Resolved model:", resolvedModel)
                           } else {
                               console.log("Target item has no model property")
                           }
                       }
                    });
                })(loader, desc);

            }
        }
        Connections {
            target: configManager
            function onComponentsChanged() {
                grid.rebuild();
            }

            function onLoadFailed(reason) {
                console.log("Config file load failed:", reason);
            }
        }

        Component.onCompleted: {
            console.log("dashbord loaded, calling rebuild");
            grid.rebuild()
        }
    }
}
