import QtQuick
import QtQuick.Layouts

Column {
    id: zoomControls
    spacing: 8

    property int zoomLevel: 13
    signal zoomIn()
    signal zoomOut()

    Rectangle {
        width: 56
        height: 56
        radius: 8
        color: "#ffffff"
        border.color: "#333333"
        border.width: 2
        opacity: zoomLevel < 18 ? 1.0 : 0.4

        Text {
            anchors.centerIn: parent
            text: "+"
            font.pixelSize: 32
            font.bold: true
            color: "#333333"
        }

        MouseArea {
            anchors.fill: parent
            enabled: zoomLevel < 18
            onClicked: zoomControls.zoomIn()
        }
    }

    Rectangle {
        width: 56
        height: 32
        radius: 4
        color: "#ffffff"
        border.color: "#333333"
        border.width: 1

        Text {
            anchors.centerIn: parent
            text: zoomLevel.toString()
            font.pixelSize: 16
            font.bold: true
            color: "#333333"
        }
    }

    Rectangle {
        width: 56
        height: 56
        radius: 8
        color: "#ffffff"
        border.color: "#333333"
        border.width: 2
        opacity: zoomLevel > 2 ? 1.0 : 0.4

        Text {
            anchors.centerIn: parent
            text: "\u2212" // minus sign
            font.pixelSize: 32
            font.bold: true
            color: "#333333"
        }

        MouseArea {
            anchors.fill: parent
            enabled: zoomLevel > 2
            onClicked: zoomControls.zoomOut()
        }
    }
}
