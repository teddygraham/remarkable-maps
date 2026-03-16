import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: searchBar
    height: 160
    radius: 12
    color: "#ffffff"
    border.color: "#333333"
    border.width: 2

    signal navigateTo(real lat, real lon, int zoom)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 8

        Text {
            text: "Go to coordinates"
            font.pixelSize: 18
            font.bold: true
            color: "#333333"
        }

        RowLayout {
            spacing: 12

            ColumnLayout {
                spacing: 4
                Text { text: "Latitude"; font.pixelSize: 14; color: "#666666" }
                Rectangle {
                    width: 160
                    height: 40
                    radius: 6
                    border.color: "#999999"
                    border.width: 1

                    TextInput {
                        id: latInput
                        anchors.fill: parent
                        anchors.margins: 8
                        font.pixelSize: 16
                        font.family: "monospace"
                        color: "#333333"
                        clip: true
                        inputMethodHints: Qt.ImhFormattedNumbersOnly
                        text: "51.505"
                    }
                }
            }

            ColumnLayout {
                spacing: 4
                Text { text: "Longitude"; font.pixelSize: 14; color: "#666666" }
                Rectangle {
                    width: 160
                    height: 40
                    radius: 6
                    border.color: "#999999"
                    border.width: 1

                    TextInput {
                        id: lonInput
                        anchors.fill: parent
                        anchors.margins: 8
                        font.pixelSize: 16
                        font.family: "monospace"
                        color: "#333333"
                        clip: true
                        inputMethodHints: Qt.ImhFormattedNumbersOnly
                        text: "-0.09"
                    }
                }
            }

            ColumnLayout {
                spacing: 4
                Text { text: "Zoom"; font.pixelSize: 14; color: "#666666" }
                Rectangle {
                    width: 80
                    height: 40
                    radius: 6
                    border.color: "#999999"
                    border.width: 1

                    TextInput {
                        id: zoomInput
                        anchors.fill: parent
                        anchors.margins: 8
                        font.pixelSize: 16
                        font.family: "monospace"
                        color: "#333333"
                        clip: true
                        inputMethodHints: Qt.ImhDigitsOnly
                        text: "13"
                    }
                }
            }

            Rectangle {
                width: 80
                height: 40
                radius: 6
                color: "#333333"
                Layout.alignment: Qt.AlignBottom

                Text {
                    anchors.centerIn: parent
                    text: "Go"
                    font.pixelSize: 18
                    font.bold: true
                    color: "#ffffff"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        var lat = parseFloat(latInput.text)
                        var lon = parseFloat(lonInput.text)
                        var zoom = parseInt(zoomInput.text)
                        if (!isNaN(lat) && !isNaN(lon) && !isNaN(zoom)) {
                            lat = Math.max(-85.05, Math.min(85.05, lat))
                            lon = Math.max(-180, Math.min(180, lon))
                            zoom = Math.max(2, Math.min(18, zoom))
                            searchBar.navigateTo(lat, lon, zoom)
                        }
                    }
                }
            }
        }
    }
}
