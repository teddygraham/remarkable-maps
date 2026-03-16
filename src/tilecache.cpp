#include "tilecache.h"
#include "mapmath.h"

#include <QStandardPaths>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QNetworkRequest>
#include <QDirIterator>

TileCache::TileCache(QObject *parent)
    : QObject(parent)
{
    m_cacheDir = QDir::homePath() + "/.remarkable-maps/cache";
    QDir().mkpath(m_cacheDir);

    connect(&m_nam, &QNetworkAccessManager::finished,
            this, &TileCache::onTileFetched);

    checkConnectivity();
}

QString TileCache::cachePath(int z, int x, int y) const
{
    return QString("%1/%2/%3/%4.png").arg(m_cacheDir).arg(z).arg(x).arg(y);
}

QString TileCache::tileUrl(int z, int x, int y) const
{
    return QString("%1/%2/%3/%4.png").arg(TILE_SERVER).arg(z).arg(x).arg(y);
}

QString TileCache::tilePath(int z, int x, int y)
{
    QString path = cachePath(z, x, y);
    if (QFile::exists(path)) {
        return "file://" + path;
    }

    // Not cached — request async fetch
    requestTile(z, x, y);
    return QString();
}

bool TileCache::hasTile(int z, int x, int y)
{
    return QFile::exists(cachePath(z, x, y));
}

void TileCache::requestTile(int z, int x, int y)
{
    TileKey key{z, x, y};
    if (m_inFlight.contains(key)) return;
    if (hasTile(z, x, y)) {
        emit tileReady(z, x, y, "file://" + cachePath(z, x, y));
        return;
    }

    if (m_online) {
        fetchTile(z, x, y);
    }
}

void TileCache::fetchTile(int z, int x, int y)
{
    TileKey key{z, x, y};
    if (m_inFlight.contains(key)) return;
    m_inFlight.insert(key);

    QNetworkRequest req(QUrl(tileUrl(z, x, y)));
    req.setRawHeader("User-Agent", USER_AGENT);

    QNetworkReply *reply = m_nam.get(req);
    reply->setProperty("tz", z);
    reply->setProperty("tx", x);
    reply->setProperty("ty", y);
}

void TileCache::onTileFetched(QNetworkReply *reply)
{
    reply->deleteLater();

    int z = reply->property("tz").toInt();
    int x = reply->property("tx").toInt();
    int y = reply->property("ty").toInt();

    TileKey key{z, x, y};
    m_inFlight.remove(key);

    if (reply->error() != QNetworkReply::NoError) {
        if (!m_online) return;
        // Network might be down
        if (reply->error() == QNetworkReply::HostNotFoundError ||
            reply->error() == QNetworkReply::UnknownNetworkError) {
            m_online = false;
            emit onlineChanged();
        }
        if (m_downloading) {
            processDownloadQueue();
        }
        return;
    }

    // Mark as online if we got a successful response
    if (!m_online) {
        m_online = true;
        emit onlineChanged();
    }

    QByteArray data = reply->readAll();
    if (data.isEmpty()) return;

    // Write to cache
    QString path = cachePath(z, x, y);
    QDir().mkpath(QFileInfo(path).absolutePath());
    QFile file(path);
    if (file.open(QIODevice::WriteOnly)) {
        file.write(data);
        file.close();
        emit tileReady(z, x, y, "file://" + path);
    }

    // Continue bulk download if active
    if (m_downloading) {
        m_pendingTiles = m_downloadQueue.size() + m_inFlight.size();
        m_downloadProgress = 1.0 - (double(m_pendingTiles) / double(m_totalDownloadTiles));
        emit pendingTilesChanged();
        emit downloadProgressChanged();
        processDownloadQueue();
    }
}

void TileCache::downloadRegion(double minLat, double minLon,
                                double maxLat, double maxLon,
                                int minZoom, int maxZoom)
{
    if (m_downloading) return;

    m_downloadQueue.clear();

    for (int z = minZoom; z <= maxZoom; ++z) {
        int x1 = MapMath::lonToTileX(minLon, z);
        int x2 = MapMath::lonToTileX(maxLon, z);
        int y1 = MapMath::latToTileY(maxLat, z);
        int y2 = MapMath::latToTileY(minLat, z);

        for (int x = x1; x <= x2; ++x) {
            for (int y = y1; y <= y2; ++y) {
                if (!hasTile(z, x, y)) {
                    m_downloadQueue.enqueue(TileKey{z, x, y});
                }
            }
        }
    }

    if (m_downloadQueue.isEmpty()) {
        emit downloadComplete();
        return;
    }

    m_totalDownloadTiles = m_downloadQueue.size();
    m_pendingTiles = m_totalDownloadTiles;
    m_downloadProgress = 0.0;
    m_downloading = true;
    emit downloadingChanged();
    emit pendingTilesChanged();
    emit downloadProgressChanged();

    processDownloadQueue();
}

void TileCache::processDownloadQueue()
{
    if (!m_downloading) return;

    if (m_downloadQueue.isEmpty() && m_inFlight.isEmpty()) {
        m_downloading = false;
        m_downloadProgress = 1.0;
        emit downloadingChanged();
        emit downloadProgressChanged();
        emit downloadComplete();
        return;
    }

    while (!m_downloadQueue.isEmpty() && m_inFlight.size() < MAX_CONCURRENT) {
        TileKey key = m_downloadQueue.dequeue();
        if (!hasTile(key.z, key.x, key.y)) {
            fetchTile(key.z, key.x, key.y);
        }
    }
}

void TileCache::cancelDownload()
{
    m_downloadQueue.clear();
    m_downloading = false;
    m_downloadProgress = 0.0;
    m_pendingTiles = 0;
    emit downloadingChanged();
    emit downloadProgressChanged();
    emit pendingTilesChanged();
}

int TileCache::estimateTileCount(double minLat, double minLon,
                                  double maxLat, double maxLon,
                                  int minZoom, int maxZoom)
{
    return MapMath::countTiles(minLat, minLon, maxLat, maxLon, minZoom, maxZoom);
}

qint64 TileCache::cacheSize()
{
    qint64 total = 0;
    QDirIterator it(m_cacheDir, {"*.png"}, QDir::Files, QDirIterator::Subdirectories);
    while (it.hasNext()) {
        it.next();
        total += it.fileInfo().size();
    }
    return total;
}

void TileCache::clearCache()
{
    QDir(m_cacheDir).removeRecursively();
    QDir().mkpath(m_cacheDir);
}

void TileCache::checkConnectivity()
{
    QNetworkRequest req(QUrl("https://tile.openstreetmap.org/0/0/0.png"));
    req.setRawHeader("User-Agent", USER_AGENT);

    QNetworkReply *reply = m_nam.get(req);
    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        m_online = (reply->error() == QNetworkReply::NoError);
        emit onlineChanged();

        // Cache the connectivity check tile
        if (m_online) {
            QByteArray data = reply->readAll();
            if (!data.isEmpty()) {
                QString path = cachePath(0, 0, 0);
                QDir().mkpath(QFileInfo(path).absolutePath());
                QFile file(path);
                if (file.open(QIODevice::WriteOnly)) {
                    file.write(data);
                }
            }
        }
        reply->deleteLater();
    });
}
