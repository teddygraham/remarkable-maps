import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    id: bookmarkPanel
    spacing: 8

    signal navigateTo(real lat, real lon, int zoom)
    signal addCurrent(string name)

    Text {
        text: "Bookmarks"
        font.pixelSize: 20
        font.bold: true
        color: "#333333"
    }

    // Add bookmark row
    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Rectangle {
            Layout.fillWidth: true
            height: 36
            radius: 6
            border.color: "#999999"
            border.width: 1

            TextInput {
                id: newBookmarkName
                anchors.fill: parent
                anchors.margins: 8
                font.pixelSize: 14
                color: "#333333"
                clip: true

                Text {
                    anchors.fill: parent
                    text: "Name this location..."
                    font.pixelSize: 14
                    color: "#bbbbbb"
                    visible: !newBookmarkName.text && !newBookmarkName.activeFocus
                }
            }
        }

        Rectangle {
            width: 60
            height: 36
            radius: 6
            color: newBookmarkName.text ? "#333333" : "#cccccc"

            Text {
                anchors.centerIn: parent
                text: "Save"
                font.pixelSize: 14
                color: "#ffffff"
            }

            MouseArea {
                anchors.fill: parent
                enabled: newBookmarkName.text.length > 0
                onClicked: {
                    bookmarkPanel.addCurrent(newBookmarkName.text)
                    newBookmarkName.text = ""
                }
            }
        }
    }

    // Bookmark list
    ListView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 4
        model: bookmarkModel

        delegate: Rectangle {
            width: parent ? parent.width : 0
            height: 52
            radius: 6
            color: delegateMouse.pressed ? "#e0e0e0" : "#ffffff"
            border.color: "#dddddd"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 8

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: model.name
                        font.pixelSize: 16
                        font.bold: true
                        color: "#333333"
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Text {
                        text: model.lat.toFixed(4) + ", " + model.lon.toFixed(4) + " z" + model.zoom
                        font.pixelSize: 12
                        font.family: "monospace"
                        color: "#888888"
                    }
                }

                // Delete button
                Rectangle {
                    width: 32
                    height: 32
                    radius: 4
                    color: deleteMouse.pressed ? "#666666" : "#transparent"
                    border.color: "#cccccc"
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: "\u00D7" // multiplication sign as X
                        font.pixelSize: 20
                        color: "#666666"
                    }

                    MouseArea {
                        id: deleteMouse
                        anchors.fill: parent
                        onClicked: bookmarkModel.removeBookmark(index)
                    }
                }
            }

            MouseArea {
                id: delegateMouse
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.rightMargin: 48 // Don't overlap delete button
                onClicked: bookmarkPanel.navigateTo(model.lat, model.lon, model.zoom)
            }
        }

        // Empty state
        Text {
            anchors.centerIn: parent
            visible: bookmarkModel.count === 0
            text: "No bookmarks yet.\nNavigate and save a location."
            font.pixelSize: 14
            color: "#aaaaaa"
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
