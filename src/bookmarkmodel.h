#pragma once

#include <QAbstractListModel>
#include <QJsonArray>
#include <QJsonObject>

struct Bookmark {
    QString name;
    double lat;
    double lon;
    int zoom;
};

class BookmarkModel : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(int count READ rowCount NOTIFY countChanged)

public:
    enum Roles { NameRole = Qt::UserRole + 1, LatRole, LonRole, ZoomRole };

    explicit BookmarkModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE void addBookmark(const QString &name, double lat, double lon, int zoom);
    Q_INVOKABLE void removeBookmark(int index);
    Q_INVOKABLE void goTo(int index);

signals:
    void countChanged();
    void navigateTo(double lat, double lon, int zoom);

private:
    void save();
    void load();
    QString storagePath() const;

    QList<Bookmark> m_bookmarks;
};
