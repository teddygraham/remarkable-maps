import QtQuick
import QtQuick.Layouts

Rectangle {
    id: statusBar
    height: 48
    color: "#f0f0f0"
    border.color: "#cccccc"
    border.width: 1

    property int zoomLevel: 13
    property real centerLat: 0
    property real centerLon: 0
    property bool online: false

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 24

        // Online/offline indicator
        Row {
            spacing: 8
            Rectangle {
                width: 12
                height: 12
                radius: 6
                color: online ? "#333333" : "#cccccc"
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: online ? "Online" : "Offline"
                font.pixelSize: 16
                color: "#444444"
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Item { Layout.fillWidth: true }

        // Coordinates
        Text {
            text: centerLat.toFixed(4) + ", " + centerLon.toFixed(4)
            font.pixelSize: 16
            font.family: "monospace"
            color: "#444444"
        }

        // Zoom level
        Text {
            text: "z" + zoomLevel
            font.pixelSize: 16
            font.bold: true
            color: "#444444"
        }
    }
}
