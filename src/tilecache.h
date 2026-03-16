#pragma once

#include <QObject>
#include <QString>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QDir>
#include <QSet>
#include <QQueue>

struct TileKey {
    int z, x, y;
    bool operator==(const TileKey &o) const { return z == o.z && x == o.x && y == o.y; }
};

inline size_t qHash(const TileKey &k, size_t seed = 0) {
    return qHash(k.z, seed) ^ qHash(k.x, seed) ^ qHash(k.y, seed);
}

class TileCache : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool online READ isOnline NOTIFY onlineChanged)
    Q_PROPERTY(bool downloading READ isDownloading NOTIFY downloadingChanged)
    Q_PROPERTY(double downloadProgress READ downloadProgress NOTIFY downloadProgressChanged)
    Q_PROPERTY(int pendingTiles READ pendingTiles NOTIFY pendingTilesChanged)

public:
    explicit TileCache(QObject *parent = nullptr);

    bool isOnline() const { return m_online; }
    bool isDownloading() const { return m_downloading; }
    double downloadProgress() const { return m_downloadProgress; }
    int pendingTiles() const { return m_pendingTiles; }

    // Returns file:// URL if cached, empty string if not (will trigger async fetch)
    Q_INVOKABLE QString tilePath(int z, int x, int y);

    // Check if tile is available locally
    Q_INVOKABLE bool hasTile(int z, int x, int y);

    // Request tile fetch from network
    Q_INVOKABLE void requestTile(int z, int x, int y);

    // Download all tiles in a bounding box for offline use
    Q_INVOKABLE void downloadRegion(double minLat, double minLon,
                                     double maxLat, double maxLon,
                                     int minZoom, int maxZoom);

    Q_INVOKABLE void cancelDownload();

    // Estimate download size
    Q_INVOKABLE int estimateTileCount(double minLat, double minLon,
                                       double maxLat, double maxLon,
                                       int minZoom, int maxZoom);

    // Cache stats
    Q_INVOKABLE qint64 cacheSize();
    Q_INVOKABLE void clearCache();

signals:
    void tileReady(int z, int x, int y, const QString &path);
    void onlineChanged();
    void downloadingChanged();
    void downloadProgressChanged();
    void pendingTilesChanged();
    void downloadComplete();
    void downloadError(const QString &error);

private slots:
    void onTileFetched(QNetworkReply *reply);
    void processDownloadQueue();

private:
    QString cachePath(int z, int x, int y) const;
    QString tileUrl(int z, int x, int y) const;
    void fetchTile(int z, int x, int y);
    void checkConnectivity();

    QNetworkAccessManager m_nam;
    QString m_cacheDir;
    bool m_online = false;
    bool m_downloading = false;
    double m_downloadProgress = 0.0;
    int m_pendingTiles = 0;
    int m_totalDownloadTiles = 0;

    QSet<TileKey> m_inFlight;
    QQueue<TileKey> m_downloadQueue;
    static constexpr int MAX_CONCURRENT = 4;
    static constexpr const char *TILE_SERVER = "https://tile.openstreetmap.org";
    static constexpr const char *USER_AGENT = "RemarkableMaps/1.0 (reMarkable Paper Tablet)";
};
