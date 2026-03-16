import QtQuick

Item {
    id: mapView

    property real centerLat: 51.505
    property real centerLon: -0.09
    property int zoomLevel: 13
    property int minZoom: 2
    property int maxZoom: 18

    // Pixel offset during drag (before committing to new center)
    property real dragOffsetX: 0
    property real dragOffsetY: 0
    property real dragStartX: 0
    property real dragStartY: 0
    property bool dragging: false

    // How many tiles to buffer beyond the visible area
    property int tileBuffer: 1

    // Tile size in pixels
    readonly property int tileSize: 256

    function zoomIn() {
        if (zoomLevel < maxZoom) {
            zoomLevel++
            refreshTiles()
        }
    }

    function zoomOut() {
        if (zoomLevel > minZoom) {
            zoomLevel--
            refreshTiles()
        }
    }

    function refreshTiles() {
        tileModel.clear()
        loadVisibleTiles()
    }

    function loadVisibleTiles() {
        var centerTileX = mapMath.lonToTileX(centerLon, zoomLevel)
        var centerTileY = mapMath.latToTileY(centerLat, zoomLevel)

        // Calculate pixel offset of center within its tile
        var pxPerLon = mapMath.pixelsPerLon(zoomLevel)
        var pxPerLat = mapMath.pixelsPerLat(centerLat, zoomLevel)

        var tileLon = mapMath.tileXToLon(centerTileX, zoomLevel)
        var tileLat = mapMath.tileYToLat(centerTileY, zoomLevel)

        var subTileOffsetX = (centerLon - tileLon) * pxPerLon
        var subTileOffsetY = (tileLat - centerLat) * pxPerLat

        // How many tiles fit in each direction from center
        var tilesH = Math.ceil(width / tileSize / 2) + tileBuffer
        var tilesV = Math.ceil(height / tileSize / 2) + tileBuffer

        var maxTile = Math.pow(2, zoomLevel) - 1

        tileModel.clear()

        for (var dy = -tilesV; dy <= tilesV; dy++) {
            for (var dx = -tilesH; dx <= tilesH; dx++) {
                var tx = centerTileX + dx
                var ty = centerTileY + dy

                // Wrap X around the world
                if (tx < 0) tx += maxTile + 1
                if (tx > maxTile) tx -= maxTile + 1
                // Clamp Y
                if (ty < 0 || ty > maxTile) continue

                // Position relative to view center
                var posX = width / 2 + dx * tileSize - subTileOffsetX
                var posY = height / 2 + dy * tileSize - subTileOffsetY

                var path = tileCache.tilePath(zoomLevel, tx, ty)

                tileModel.append({
                    tileX: tx,
                    tileY: ty,
                    tileZ: zoomLevel,
                    posX: posX,
                    posY: posY,
                    tilePath: path || ""
                })
            }
        }
    }

    ListModel {
        id: tileModel
    }

    // Tile rendering layer
    Item {
        id: tileContainer
        anchors.fill: parent
        x: dragOffsetX
        y: dragOffsetY

        Repeater {
            model: tileModel

            Image {
                x: model.posX
                y: model.posY
                width: tileSize
                height: tileSize
                source: model.tilePath
                asynchronous: true
                fillMode: Image.PreserveAspectFit
                cache: true

                // Placeholder while loading
                Rectangle {
                    anchors.fill: parent
                    color: "#f0f0f0"
                    border.color: "#e0e0e0"
                    border.width: 1
                    visible: parent.status !== Image.Ready

                    Text {
                        anchors.centerIn: parent
                        text: model.tileZ + "/" + model.tileX + "/" + model.tileY
                        font.pixelSize: 12
                        color: "#cccccc"
                    }
                }
            }
        }
    }

    // Touch/mouse handling for pan
    MouseArea {
        id: dragArea
        anchors.fill: parent

        onPressed: {
            dragStartX = mouseX
            dragStartY = mouseY
            dragging = true
        }

        onPositionChanged: {
            if (dragging) {
                dragOffsetX = mouseX - dragStartX
                dragOffsetY = mouseY - dragStartY
            }
        }

        onReleased: {
            if (dragging) {
                // Convert pixel offset to coordinate offset
                var pxPerLon = mapMath.pixelsPerLon(zoomLevel)
                var pxPerLat = mapMath.pixelsPerLat(centerLat, zoomLevel)

                centerLon -= dragOffsetX / pxPerLon
                centerLat += dragOffsetY / pxPerLat

                // Clamp latitude
                if (centerLat > 85.05) centerLat = 85.05
                if (centerLat < -85.05) centerLat = -85.05

                // Wrap longitude
                while (centerLon > 180) centerLon -= 360
                while (centerLon < -180) centerLon += 360

                dragOffsetX = 0
                dragOffsetY = 0
                dragging = false

                refreshTiles()
            }
        }
    }

    // Handle async tile loads
    Connections {
        target: tileCache
        function onTileReady(z, x, y, path) {
            if (z !== zoomLevel) return
            for (var i = 0; i < tileModel.count; i++) {
                var item = tileModel.get(i)
                if (item.tileX === x && item.tileY === y && item.tileZ === z) {
                    tileModel.setProperty(i, "tilePath", path)
                    break
                }
            }
        }
    }

    // Crosshair at center
    Rectangle {
        anchors.centerIn: parent
        width: 2
        height: 24
        color: "#333333"
        opacity: 0.5
    }
    Rectangle {
        anchors.centerIn: parent
        width: 24
        height: 2
        color: "#333333"
        opacity: 0.5
    }

    Component.onCompleted: refreshTiles()
}
