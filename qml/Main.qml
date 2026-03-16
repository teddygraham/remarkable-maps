import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    visible: true
    visibility: "FullScreen"
    color: "#ffffff"
    title: "Remarkable Maps"

    property bool sidebarOpen: false

    StackLayout {
        id: pageStack
        anchors.fill: parent
        currentIndex: 0

        // Main map page
        Item {
            id: mapPage

            MapView {
                id: mapView
                anchors.fill: parent
                anchors.bottomMargin: statusBar.height
            }

            StatusBar {
                id: statusBar
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                zoomLevel: mapView.zoomLevel
                centerLat: mapView.centerLat
                centerLon: mapView.centerLon
                online: tileCache.online
            }

            ZoomControls {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: 20
                zoomLevel: mapView.zoomLevel
                onZoomIn: mapView.zoomIn()
                onZoomOut: mapView.zoomOut()
            }

            // Menu button (top-left)
            Rectangle {
                id: menuButton
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.margins: 16
                width: 56
                height: 56
                radius: 8
                color: "#ffffff"
                border.color: "#333333"
                border.width: 2

                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    Repeater {
                        model: 3
                        Rectangle {
                            width: 24
                            height: 3
                            radius: 1
                            color: "#333333"
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.sidebarOpen = !root.sidebarOpen
                }
            }

            // Search button (top-right)
            Rectangle {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                width: 56
                height: 56
                radius: 8
                color: "#ffffff"
                border.color: "#333333"
                border.width: 2

                Text {
                    anchors.centerIn: parent
                    text: "\u2315" // search icon
                    font.pixelSize: 28
                    color: "#333333"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: searchBar.visible = !searchBar.visible
                }
            }

            // Search bar overlay
            SearchBar {
                id: searchBar
                visible: false
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 80
                onNavigateTo: {
                    mapView.centerLat = lat
                    mapView.centerLon = lon
                    mapView.zoomLevel = zoom
                    mapView.refreshTiles()
                    searchBar.visible = false
                }
            }

            // Sidebar overlay
            Rectangle {
                id: sidebar
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                width: 360
                color: "#f8f8f8"
                border.color: "#cccccc"
                border.width: 1
                visible: root.sidebarOpen

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    Text {
                        text: "Remarkable Maps"
                        font.pixelSize: 28
                        font.bold: true
                        color: "#222222"
                    }

                    Rectangle { height: 1; Layout.fillWidth: true; color: "#cccccc" }

                    // Bookmarks section
                    BookmarkPanel {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        onNavigateTo: {
                            mapView.centerLat = lat
                            mapView.centerLon = lon
                            mapView.zoomLevel = zoom
                            mapView.refreshTiles()
                            root.sidebarOpen = false
                        }
                        onAddCurrent: {
                            bookmarkModel.addBookmark(name, mapView.centerLat, mapView.centerLon, mapView.zoomLevel)
                        }
                    }

                    Rectangle { height: 1; Layout.fillWidth: true; color: "#cccccc" }

                    // Download section
                    DownloadPanel {
                        Layout.fillWidth: true
                        mapView: mapView
                    }

                    Rectangle { height: 1; Layout.fillWidth: true; color: "#cccccc" }

                    // Cache info
                    Text {
                        text: "Cache: " + (tileCache.cacheSize() / 1024 / 1024) + " MB"
                        font.pixelSize: 16
                        color: "#666666"
                    }

                    Item { Layout.fillHeight: true }

                    // Close sidebar
                    Rectangle {
                        Layout.fillWidth: true
                        height: 48
                        radius: 8
                        color: "#333333"

                        Text {
                            anchors.centerIn: parent
                            text: "Close"
                            font.pixelSize: 18
                            color: "#ffffff"
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.sidebarOpen = false
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: bookmarkModel
        function onNavigateTo(lat, lon, zoom) {
            mapView.centerLat = lat
            mapView.centerLon = lon
            mapView.zoomLevel = zoom
            mapView.refreshTiles()
        }
    }
}
