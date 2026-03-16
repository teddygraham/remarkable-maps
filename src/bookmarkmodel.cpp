#include "bookmarkmodel.h"

#include <QDir>
#include <QFile>
#include <QJsonDocument>

BookmarkModel::BookmarkModel(QObject *parent)
    : QAbstractListModel(parent)
{
    load();
}

int BookmarkModel::rowCount(const QModelIndex &) const
{
    return m_bookmarks.size();
}

QVariant BookmarkModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= m_bookmarks.size())
        return {};

    const auto &bm = m_bookmarks[index.row()];
    switch (role) {
    case NameRole: return bm.name;
    case LatRole:  return bm.lat;
    case LonRole:  return bm.lon;
    case ZoomRole: return bm.zoom;
    }
    return {};
}

QHash<int, QByteArray> BookmarkModel::roleNames() const
{
    return {
        {NameRole, "name"},
        {LatRole, "lat"},
        {LonRole, "lon"},
        {ZoomRole, "zoom"},
    };
}

void BookmarkModel::addBookmark(const QString &name, double lat, double lon, int zoom)
{
    beginInsertRows(QModelIndex(), m_bookmarks.size(), m_bookmarks.size());
    m_bookmarks.append({name, lat, lon, zoom});
    endInsertRows();
    emit countChanged();
    save();
}

void BookmarkModel::removeBookmark(int index)
{
    if (index < 0 || index >= m_bookmarks.size()) return;
    beginRemoveRows(QModelIndex(), index, index);
    m_bookmarks.removeAt(index);
    endRemoveRows();
    emit countChanged();
    save();
}

void BookmarkModel::goTo(int index)
{
    if (index < 0 || index >= m_bookmarks.size()) return;
    const auto &bm = m_bookmarks[index];
    emit navigateTo(bm.lat, bm.lon, bm.zoom);
}

void BookmarkModel::save()
{
    QJsonArray arr;
    for (const auto &bm : m_bookmarks) {
        QJsonObject obj;
        obj["name"] = bm.name;
        obj["lat"] = bm.lat;
        obj["lon"] = bm.lon;
        obj["zoom"] = bm.zoom;
        arr.append(obj);
    }

    QString path = storagePath();
    QDir().mkpath(QFileInfo(path).absolutePath());
    QFile file(path);
    if (file.open(QIODevice::WriteOnly)) {
        file.write(QJsonDocument(arr).toJson(QJsonDocument::Compact));
    }
}

void BookmarkModel::load()
{
    QFile file(storagePath());
    if (!file.open(QIODevice::ReadOnly)) return;

    QJsonArray arr = QJsonDocument::fromJson(file.readAll()).array();
    for (const auto &v : arr) {
        QJsonObject obj = v.toObject();
        m_bookmarks.append({
            obj["name"].toString(),
            obj["lat"].toDouble(),
            obj["lon"].toDouble(),
            obj["zoom"].toInt(13),
        });
    }
}

QString BookmarkModel::storagePath() const
{
    return QDir::homePath() + "/.remarkable-maps/bookmarks.json";
}
