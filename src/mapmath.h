#pragma once

#include <cmath>
#include <QObject>

class MapMath : public QObject {
    Q_OBJECT
public:
    explicit MapMath(QObject *parent = nullptr) : QObject(parent) {}

    static constexpr double PI = 3.14159265358979323846;

    // Convert longitude to tile X coordinate
    Q_INVOKABLE static int lonToTileX(double lon, int zoom) {
        return static_cast<int>(std::floor((lon + 180.0) / 360.0 * std::pow(2, zoom)));
    }

    // Convert latitude to tile Y coordinate
    Q_INVOKABLE static int latToTileY(double lat, int zoom) {
        double latRad = lat * PI / 180.0;
        return static_cast<int>(std::floor(
            (1.0 - std::log(std::tan(latRad) + 1.0 / std::cos(latRad)) / PI) / 2.0 * std::pow(2, zoom)));
    }

    // Convert tile X to longitude (north-west corner)
    Q_INVOKABLE static double tileXToLon(int x, int zoom) {
        return x / std::pow(2, zoom) * 360.0 - 180.0;
    }

    // Convert tile Y to latitude (north-west corner)
    Q_INVOKABLE static double tileYToLat(int y, int zoom) {
        double n = PI - 2.0 * PI * y / std::pow(2, zoom);
        return 180.0 / PI * std::atan(0.5 * (std::exp(n) - std::exp(-n)));
    }

    // How many pixels per degree of longitude at a given zoom
    Q_INVOKABLE static double pixelsPerLon(int zoom) {
        return 256.0 * std::pow(2, zoom) / 360.0;
    }

    // How many pixels per degree of latitude at a given zoom and latitude
    Q_INVOKABLE static double pixelsPerLat(double lat, int zoom) {
        double latRad = lat * PI / 180.0;
        return 256.0 * std::pow(2, zoom) / (2.0 * PI) * (1.0 / std::cos(latRad));
    }

    // Count tiles in a bounding box for given zoom range
    Q_INVOKABLE static int countTiles(double minLat, double minLon,
                                       double maxLat, double maxLon,
                                       int minZoom, int maxZoom) {
        int total = 0;
        for (int z = minZoom; z <= maxZoom; ++z) {
            int x1 = lonToTileX(minLon, z);
            int x2 = lonToTileX(maxLon, z);
            int y1 = latToTileY(maxLat, z); // maxLat = lower Y
            int y2 = latToTileY(minLat, z);
            total += (x2 - x1 + 1) * (y2 - y1 + 1);
        }
        return total;
    }
};
