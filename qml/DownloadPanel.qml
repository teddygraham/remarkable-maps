import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    id: downloadPanel
    spacing: 8

    property var mapView: null

    Text {
        text: "Offline Download"
        font.pixelSize: 20
        font.bold: true
        color: "#333333"
    }

    Text {
        text: tileCache.online
              ? "Download visible area for offline use"
              : "Connect to WiFi to download maps"
        font.pixelSize: 14
        color: "#666666"
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }

    // Zoom range selector
    RowLayout {
        Layout.fillWidth: true
        spacing: 12
        visible: !tileCache.downloading

        Text {
            text: "Zoom range:"
            font.pixelSize: 14
            color: "#666666"
        }

        SpinBox {
            id: minZoomSpin
            from: 2
            to: maxZoomSpin.value
            value: Math.max(2, mapView ? mapView.zoomLevel - 1 : 12)
            font.pixelSize: 14
        }

        Text {
            text: "to"
            font.pixelSize: 14
            color: "#666666"
        }

        SpinBox {
            id: maxZoomSpin
            from: minZoomSpin.value
            to: 16
            value: Math.min(16, mapView ? mapView.zoomLevel + 2 : 15)
            font.pixelSize: 14
        }
    }

    // Tile count estimate
    Text {
        visible: !tileCache.downloading && mapView
        text: {
            if (!mapView) return ""
            var pxPerLon = mapMath.pixelsPerLon(mapView.zoomLevel)
            var pxPerLat = mapMath.pixelsPerLat(mapView.centerLat, mapView.zoomLevel)
            var halfW = mapView.width / 2 / pxPerLon
            var halfH = mapView.height / 2 / pxPerLat
            var count = tileCache.estimateTileCount(
                mapView.centerLat - halfH, mapView.centerLon - halfW,
                mapView.centerLat + halfH, mapView.centerLon + halfW,
                minZoomSpin.value, maxZoomSpin.value
            )
            return "~" + count + " tiles (~" + Math.round(count * 15 / 1024) + " MB)"
        }
        font.pixelSize: 14
        color: "#888888"
    }

    // Download button
    Rectangle {
        Layout.fillWidth: true
        height: 44
        radius: 8
        color: tileCache.online && !tileCache.downloading ? "#333333" : "#cccccc"
        visible: !tileCache.downloading

        Text {
            anchors.centerIn: parent
            text: "Download Region"
            font.pixelSize: 16
            font.bold: true
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            enabled: tileCache.online && !tileCache.downloading && mapView
            onClicked: {
                var pxPerLon = mapMath.pixelsPerLon(mapView.zoomLevel)
                var pxPerLat = mapMath.pixelsPerLat(mapView.centerLat, mapView.zoomLevel)
                var halfW = mapView.width / 2 / pxPerLon
                var halfH = mapView.height / 2 / pxPerLat
                tileCache.downloadRegion(
                    mapView.centerLat - halfH, mapView.centerLon - halfW,
                    mapView.centerLat + halfH, mapView.centerLon + halfW,
                    minZoomSpin.value, maxZoomSpin.value
                )
            }
        }
    }

    // Progress bar
    ColumnLayout {
        Layout.fillWidth: true
        visible: tileCache.downloading
        spacing: 8

        Rectangle {
            Layout.fillWidth: true
            height: 24
            radius: 12
            color: "#e0e0e0"

            Rectangle {
                width: parent.width * tileCache.downloadProgress
                height: parent.height
                radius: 12
                color: "#333333"
            }
        }

        Text {
            text: Math.round(tileCache.downloadProgress * 100) + "% (" + tileCache.pendingTiles + " remaining)"
            font.pixelSize: 14
            color: "#666666"
        }

        Rectangle {
            Layout.fillWidth: true
            height: 36
            radius: 6
            color: "#999999"

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                font.pixelSize: 14
                color: "#ffffff"
            }

            MouseArea {
                anchors.fill: parent
                onClicked: tileCache.cancelDownload()
            }
        }
    }
}
