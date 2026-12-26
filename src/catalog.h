#pragma once
#include <QObject>
#include <QVariantList>
#include <QVariantMap>
#include <QSettings>
#include <QHash>
#include <QStringList>
class Catalog final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool historyEnabled READ historyEnabled WRITE setHistoryEnabled NOTIFY changed)
public:
    explicit Catalog(QObject *parent=nullptr);
    bool valid() const { return !entries.isEmpty(); }
    bool historyEnabled() const;
    void setHistoryEnabled(bool enabled);
    Q_INVOKABLE QVariantList search(const QString &query, const QString &category) const;
    Q_INVOKABLE bool copy(const QString &emoji);
    Q_INVOKABLE void toggleFavorite(const QString &emoji);
    Q_INVOKABLE void clearHistory();
    Q_INVOKABLE bool isFavorite(const QString &emoji) const;
    Q_INVOKABLE int count() const { return entries.size(); }
    static QString normalize(QString value);
signals:
    void changed();
private:
    QVariantList entries;
    QHash<QString,QVariantMap> byEmoji;
    QSettings settings;
    QStringList recent, favorites;
};
