import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Perspicio.UI

GlassWindow {
    id: win
    visible: true
    width: 540; height: 490
    minimumWidth: 360; minimumHeight: 350
    title: "PEmoji"
    property string category: "all"
    property var results: []
    property string message: ""
    property var categories: [
        {key:"all",label:"Todos",glyph:"◉"}, {key:"recent",label:"Recentes",glyph:"◷"},
        {key:"favorites",label:"Favoritos",glyph:"★"}, {key:"faces",label:"Rostos",glyph:"😀"},
        {key:"people",label:"Pessoas",glyph:"👋"}, {key:"nature",label:"Natureza",glyph:"🌿"},
        {key:"food",label:"Comida",glyph:"🍎"}, {key:"travel",label:"Viagem",glyph:"🚗"},
        {key:"activity",label:"Atividades",glyph:"⚽"}, {key:"objects",label:"Objetos",glyph:"💡"},
        {key:"symbols",label:"Símbolos",glyph:"❤️"}, {key:"flags",label:"Bandeiras",glyph:"🏳️"}]
    function refresh(reset) {
        if (!search || !grid) return
        results = catalog.search(search.text, category)
        if (reset) { grid.currentIndex = results.length ? 0 : -1; grid.positionViewAtBeginning() }
    }
    function choose(e) {
        if (catalog.copy(e)) { message = e + "  Copiado — Ctrl+V para colar"; feedback.restart() }
    }
    function moveGrid(delta) {
        if (!results.length) return
        grid.currentIndex = Math.max(0, Math.min(results.length-1, grid.currentIndex+delta))
        grid.positionViewAtIndex(grid.currentIndex, GridView.Contain)
    }
    Component.onCompleted: { refresh(true); search.forceActiveFocus() }
    Connections { target: catalog; function onChanged() { win.refresh(false) } }
    Timer { id: feedback; interval: 2500; onTriggered: win.message = "" }
    Shortcut { sequence: "Ctrl+F"; onActivated: search.forceActiveFocus() }
    Shortcut { sequence: "Esc"; onActivated: { if(search.text.length) search.clear(); else win.close() } }
    Shortcut { sequence: "Ctrl+Q"; onActivated: win.close() }
    GlassMenu {
        id: menu
        GlassMenuItem { text: catalog.historyEnabled ? "Desativar recentes" : "Ativar recentes"; onTriggered: catalog.historyEnabled = !catalog.historyEnabled }
        GlassMenuItem { text: "Limpar recentes"; onTriggered: catalog.clearHistory() }
        GlassMenuSeparator {}
        GlassMenuItem { text: "Sobre o PEmoji"; onTriggered: about.open() }
        GlassMenuItem { text: "Sair"; onTriggered: win.close() }
    }
    AboutDialog { id: about; appName: "PEmoji"; version: "0.1.0"; iconSource: "qrc:/data/pemoji.svg"; description: "Seletor de emojis do Perspicio OS"; details: "Licença MIT · Funciona offline\nSem telemetria ou publicidade." }
    ColumnLayout {
        anchors.fill: parent; spacing: 0
        TitleBar {
            leftMargin: 18
            Text { text: "PEmoji"; color: Theme.text; font.pixelSize: Theme.fontTitle; font.weight: Font.DemiBold; Layout.fillWidth: true }
            ToolbarButton { id: more; glyph: "⋯"; accessibleName: "Menu"; onClicked: menu.popup(more, more.width-Theme.menuWidth, more.height+4) }
        }
        ColumnLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; Layout.margins: 14; spacing: 10
            SearchField {
                id: search; Layout.fillWidth: true; placeholderText: "Buscar emoji…"
                onTextChanged: { if(text.length && win.category !== "all") win.category="all"; win.refresh(true) }
                Keys.onDownPressed: { win.moveGrid(Math.max(1,Math.floor(grid.width/grid.cellWidth))) }
                Keys.onUpPressed: { win.moveGrid(-Math.max(1,Math.floor(grid.width/grid.cellWidth))) }
                Keys.onReturnPressed: { if(grid.currentIndex>=0 && grid.currentIndex<win.results.length) win.choose(win.results[grid.currentIndex].emoji) }
                Keys.onEnterPressed: { if(grid.currentIndex>=0 && grid.currentIndex<win.results.length) win.choose(win.results[grid.currentIndex].emoji) }
            }
            Flickable {
                Layout.fillWidth: true; Layout.preferredHeight: 42; contentWidth: categoryRow.width; contentHeight: height; clip: true
                Row {
                    id: categoryRow; spacing: 4
                    Repeater {
                        model: win.categories
                        delegate: Button {
                            required property var modelData
                            width: 39; height: 38; text: modelData.glyph; hoverEnabled: true
                            Accessible.name: modelData.label
                            contentItem: Text { text: parent.text; font.pixelSize: 20; color: Theme.text; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                            background: Rectangle { radius: Theme.itemRadius; color: win.category===modelData.key?Theme.selected:parent.hovered?Theme.hover:"transparent" }
                            ToolTip.visible: hovered; ToolTip.text: modelData.label; ToolTip.delay: 500
                            onClicked: { search.clear(); win.category=modelData.key; win.refresh(true) }
                        }
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Text { color: Theme.text; font.pixelSize: 14; font.weight: Font.DemiBold; text: win.categories.find(c=>c.key===win.category).label; Layout.fillWidth: true }
                Text { color: Theme.subtext; font.pixelSize: 12; text: win.results.length + " emojis" }
            }
            Item {
                Layout.fillWidth: true; Layout.fillHeight: true
                GridView {
                    id: grid; anchors.fill: parent; clip: true; cellWidth: 52; cellHeight: 54; model: win.results; keyNavigationEnabled: true
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                    delegate: Button {
                        id: tile
                        required property var modelData
                        required property int index
                        width: grid.cellWidth-4; height: grid.cellHeight-4; hoverEnabled: true
                        Accessible.name: modelData.pt
                        contentItem: Text { text: tile.modelData.emoji; font.family: "Noto Color Emoji"; font.pixelSize: 27; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        background: Rectangle { radius: Theme.itemRadius; color: tile.index===grid.currentIndex?Theme.selected:tile.hovered?Theme.hover:"transparent" }
                        Text { anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 2; text: "★"; color: Theme.accent; font.pixelSize: 10; visible: tile.modelData.favorite }
                        ToolTip.visible: hovered; ToolTip.delay: 450; ToolTip.text: modelData.pt + " · " + modelData.en + "\nClique direito: favorito"
                        onClicked: { grid.currentIndex=index; win.choose(modelData.emoji) }
                        TapHandler { acceptedButtons: Qt.RightButton; onTapped: catalog.toggleFavorite(tile.modelData.emoji) }
                    }
                    Keys.onReturnPressed: { if(currentIndex>=0 && currentIndex<win.results.length) win.choose(win.results[currentIndex].emoji) }
                    Keys.onEnterPressed: { if(currentIndex>=0 && currentIndex<win.results.length) win.choose(win.results[currentIndex].emoji) }
                    Keys.onPressed: event=>{ if(event.key===Qt.Key_F && currentIndex>=0 && currentIndex<win.results.length){catalog.toggleFavorite(win.results[currentIndex].emoji);event.accepted=true} }
                }
                Text { anchors.centerIn: parent; visible: !win.results.length; text: win.category==="recent"?"Nenhum emoji recente":win.category==="favorites"?"Clique direito em um emoji para favoritar":"Nenhum emoji encontrado"; color: Theme.subtext; font.pixelSize: 13 }
            }
            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.border }
            RowLayout {
                Layout.fillWidth: true
                Text { Layout.fillWidth: true; elide: Text.ElideRight; color: Theme.subtext; font.pixelSize: 12; text: win.message || (grid.currentIndex>=0 && grid.currentIndex<win.results.length ? win.results[grid.currentIndex].pt : "Clique para copiar") }
                ToolbarButton { glyph: "★"; accessibleName: "Alternar favorito"; enabled: grid.currentIndex>=0 && grid.currentIndex<win.results.length; onClicked: catalog.toggleFavorite(win.results[grid.currentIndex].emoji) }
            }
        }
    }
}
