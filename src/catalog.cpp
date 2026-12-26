#include "catalog.h"
#include <QFile>
#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>
#include <QGuiApplication>
#include <QClipboard>
#include <QRegularExpression>
QString Catalog::normalize(QString value) {
    value = value.normalized(QString::NormalizationForm_D).toCaseFolded();
    value.remove(QRegularExpression(QStringLiteral("\\p{M}")));
    return value.simplified();
}
Catalog::Catalog(QObject *parent): QObject(parent), settings("Perspicio", "PEmoji") {
    QFile f(":/data/emoji.json");
    if (!f.open(QIODevice::ReadOnly)) return;
    for (const auto &v: QJsonDocument::fromJson(f.readAll()).array()) {
        auto m=v.toObject().toVariantMap();
        const auto e=m.value("emoji").toString();
        if(e.isEmpty() || byEmoji.contains(e)) continue;
        m["key"]=normalize(m.value("pt").toString()+" "+m.value("en").toString()+" "+e);
        entries.append(m); byEmoji.insert(e,m);
    }
    auto load=[this](const QString &key,int limit){
        QStringList out;
        for(const auto &e:settings.value(key).toStringList()) {
            if(byEmoji.contains(e)&&!out.contains(e)) out.append(e);
            if(out.size()>=limit) break;
        }
        return out;
    };
    recent=historyEnabled()?load("recent",48):QStringList{};
    favorites=load("favorites",256);
}
bool Catalog::historyEnabled() const { return settings.value("historyEnabled",true).toBool(); }
void Catalog::setHistoryEnabled(bool enabled) {
    settings.setValue("historyEnabled",enabled);
    if(!enabled){recent.clear();settings.remove("recent");}
    settings.sync(); emit changed();
}
QVariantList Catalog::search(const QString &query,const QString &category) const {
    QVariantList source, result;
    if(category=="recent"||category=="favorites") {
        const auto &list=category=="recent"?recent:favorites;
        for(const auto &e:list) source.append(byEmoji.value(e));
    } else source=entries;
    const auto terms=normalize(query).split(' ',Qt::SkipEmptyParts);
    for(const auto &v:source){
        auto m=v.toMap();
        if(category!="all"&&category!="recent"&&category!="favorites"&&m.value("category").toString()!=category) continue;
        bool match=true;
        for(const auto &t:terms) if(!m.value("key").toString().contains(t)){match=false;break;}
        if(match){m["favorite"]=favorites.contains(m.value("emoji").toString());result.append(m);}
    }
    return result;
}
bool Catalog::copy(const QString &emoji){
    if(!byEmoji.contains(emoji)||!qGuiApp) return false;
    QGuiApplication::clipboard()->setText(emoji);
    if(historyEnabled()) {recent.removeAll(emoji);recent.prepend(emoji);while(recent.size()>48)recent.removeLast();settings.setValue("recent",recent);settings.sync();emit changed();}
    return true;
}
void Catalog::toggleFavorite(const QString &emoji){
    if(!byEmoji.contains(emoji))return;
    if(!favorites.removeAll(emoji)){if(favorites.size()>=256)return;favorites.prepend(emoji);}
    settings.setValue("favorites",favorites);settings.sync();emit changed();
}
void Catalog::clearHistory(){recent.clear();settings.remove("recent");settings.sync();emit changed();}
bool Catalog::isFavorite(const QString &emoji)const{return favorites.contains(emoji);}
