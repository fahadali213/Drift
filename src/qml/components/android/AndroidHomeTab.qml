import QtQuick
import QtQuick.Controls.Basic
import Drift

// Home's first tab, Eizora Studio style: a big wordmark, two large start cards
// (Quick edit in blue, New project in black), recent projects, then the quick tools.
Item {
    id: root

    signal newProjectRequested()
    signal quickActionRequested(string actionId)
    signal openProjectRequested()
    signal openRecentRequested(string path)
    signal seeAllRequested()

    // Add an entry here and it appears in the grid; AndroidMain.runQuickAction(id) handles it.
    // "quick" is the big Quick edit card above, so it is not repeated in the grid.
    readonly property var quickActions: [
        { id: "filter", label: qsTr("Effects"), icon: Theme.icons.wand },
        { id: "adjust", label: qsTr("Adjust"), icon: Theme.icons.sliders },
        { id: "sticker", label: qsTr("Sticker"), icon: Theme.icons.smile },
        { id: "text", label: qsTr("Text"), icon: Theme.icons.type },
        { id: "crop", label: qsTr("Crop"), icon: Theme.icons.crop },
        { id: "trim", label: qsTr("Trim"), icon: Theme.icons.scissors },
        { id: "toAudio", label: qsTr("Video to audio"), icon: Theme.icons.music },
        { id: "toVideo", label: qsTr("Image to video"), icon: Theme.icons.image }
    ]

    readonly property var recents: EditorState.projectFile.recentProjects
    readonly property var recentCards: {
        const out = []
        for (let i = 0; i < Math.min(root.recents.length, 12); ++i)
            out.push(root.recents[i])
        return out
    }

    component StartCard: AbstractButton {
        id: card

        property string title: ""
        property string subtitle: ""
        property string glyph: ""
        property color cardColor: Theme.primary
        property color cardColorPressed: Theme.c.androidHomeStartTile.primaryBackgroundPressed
        property color cardForeground: Theme.primaryForeground
        property bool gradient: false

        height: 152
        scale: card.down ? Theme.pressScale : 1.0
        Behavior on scale {
            NumberAnimation { duration: Theme.durationPress; easing.type: Theme.easing }
        }

        Accessible.role: Accessible.Button
        Accessible.name: card.title

        background: Rectangle {
            radius: Theme.radiusLg * 1.6
            color: card.gradient ? "transparent"
                                 : (card.down ? card.cardColorPressed : card.cardColor)
            gradient: card.gradient ? blueGradient : null

            Gradient {
                id: blueGradient
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Theme.c.androidHomeStartTile.primaryBackground }
                GradientStop { position: 1.0; color: Theme.c.androidHomeStartTile.primaryBackgroundPressed }
            }
        }

        contentItem: Column {
            anchors.centerIn: parent
            width: parent.width - Theme.spacingXl * 2
            spacing: Theme.spacingSm

            IconGlyph {
                anchors.horizontalCenter: parent.horizontalCenter
                glyph: card.glyph
                iconSize: 34
                iconColor: card.cardForeground
            }

            Text {
                width: parent.width
                text: card.title
                horizontalAlignment: Text.AlignHCenter
                color: card.cardForeground
                font.family: Theme.fontFamily
                font.pixelSize: 19
                font.weight: Font.Bold
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: card.subtitle
                horizontalAlignment: Text.AlignHCenter
                color: card.cardForeground
                opacity: 0.85
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeXs
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
    }

    Flickable {
        anchors.fill: parent
        contentWidth: width
        contentHeight: pageColumn.implicitHeight + Theme.spacing2xl
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick

        Column {
            id: pageColumn
            width: parent.width
            spacing: Theme.spacing2xl
            topPadding: Theme.spacingLg

            readonly property real contentWidth: width - Theme.androidPagePadding * 2

            Column {
                x: Theme.androidPagePadding
                width: pageColumn.contentWidth
                spacing: Theme.spacingXs

                Text {
                    text: qsTr("Eizora Studio")
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 40
                    font.weight: Font.Bold
                }

                Text {
                    text: qsTr("Video Editor")
                    color: Theme.mutedForeground
                    font.family: Theme.fontFamily
                    font.pixelSize: 17
                }
            }

            Row {
                x: Theme.androidPagePadding
                width: pageColumn.contentWidth
                spacing: Theme.spacingMd

                readonly property real cardWidth: (width - spacing) / 2

                StartCard {
                    width: parent.cardWidth
                    title: qsTr("Quick edit")
                    subtitle: qsTr("Pick a clip, start now")
                    glyph: Theme.icons.sparkles
                    gradient: true
                    onClicked: {
                        Haptics.select()
                        root.quickActionRequested("quick")
                    }
                }

                StartCard {
                    width: parent.cardWidth
                    title: qsTr("New project")
                    subtitle: qsTr("Choose a canvas, start empty")
                    glyph: Theme.icons.plus
                    cardColor: Theme.foreground
                    cardColorPressed: Theme.mutedForeground
                    cardForeground: Theme.appBackground
                    onClicked: {
                        Haptics.select()
                        root.newProjectRequested()
                    }
                }
            }

            Column {
                width: parent.width
                spacing: Theme.spacingMd

                Item {
                    x: Theme.androidPagePadding
                    width: pageColumn.contentWidth
                    height: Math.max(recentsLabel.implicitHeight, openButton.height)

                    Text {
                        id: recentsLabel
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Recent projects")
                        color: Theme.foreground
                        font.family: Theme.fontFamily
                        font.pixelSize: 24
                        font.weight: Font.Bold
                    }

                    ThemedButton {
                        id: openButton
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        variant: "secondary"
                        text: qsTr("Open")
                        onClicked: root.openProjectRequested()
                    }
                }

                Column {
                    x: Theme.androidPagePadding
                    width: pageColumn.contentWidth
                    visible: root.recents.length === 0
                    spacing: Theme.spacingMd
                    topPadding: Theme.spacingXl
                    bottomPadding: Theme.spacingXl

                    IconGlyph {
                        anchors.horizontalCenter: parent.horizontalCenter
                        glyph: Theme.icons.folder
                        iconSize: 64
                        iconColor: Theme.mutedForeground
                    }

                    Text {
                        width: parent.width
                        text: qsTr("Nothing here yet — projects you save will show up in this list.")
                        horizontalAlignment: Text.AlignHCenter
                        color: Theme.mutedForeground
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeBase
                        wrapMode: Text.WordWrap
                    }
                }

                ListView {
                    width: parent.width
                    height: visible ? contentItem.childrenRect.height : 0
                    visible: root.recents.length > 0
                    orientation: ListView.Horizontal
                    spacing: Theme.spacingMd
                    leftMargin: Theme.androidPagePadding
                    rightMargin: Theme.androidPagePadding
                    boundsBehavior: Flickable.StopAtBounds
                    model: root.recentCards

                    delegate: AndroidHomeRecentCard {
                        width: 168
                        onOpenRequested: (path) => root.openRecentRequested(path)
                    }
                }
            }

            Column {
                width: parent.width
                spacing: Theme.spacingMd

                Text {
                    x: Theme.androidPagePadding
                    text: qsTr("Quick tools")
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: 24
                    font.weight: Font.Bold
                }

                Grid {
                    id: actionGrid
                    x: Theme.androidPagePadding
                    width: pageColumn.contentWidth
                    columns: 4
                    rowSpacing: Theme.spacingLg
                    columnSpacing: Theme.spacingMd

                    readonly property real cellWidth: (width - columnSpacing * (columns - 1)) / columns

                    Repeater {
                        model: root.quickActions

                        delegate: AbstractButton {
                            id: tile
                            required property var modelData

                            width: actionGrid.cellWidth
                            implicitHeight: tileColumn.implicitHeight
                            scale: tile.down ? Theme.pressScale : 1.0
                            Behavior on scale {
                                NumberAnimation { duration: Theme.durationPress; easing.type: Theme.easing }
                            }

                            Accessible.role: Accessible.Button
                            Accessible.name: tile.modelData.label

                            onClicked: {
                                Haptics.select()
                                root.quickActionRequested(tile.modelData.id)
                            }

                            contentItem: Column {
                                id: tileColumn
                                spacing: Theme.spacingSm

                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: Math.min(tile.width, 64)
                                    height: width
                                    radius: Theme.radiusLg * 1.4
                                    color: tile.down ? Theme.c.androidHomeStartTile.backgroundPressed
                                                     : Theme.c.androidHomeStartTile.background
                                    border.width: Theme.c.androidHomeStartTile.borderWidth
                                    border.color: Theme.c.androidHomeStartTile.border

                                    IconGlyph {
                                        anchors.centerIn: parent
                                        glyph: tile.modelData.icon
                                        iconSize: Theme.iconSizeLg
                                        iconColor: Theme.primary
                                    }
                                }

                                Text {
                                    width: parent.width
                                    text: tile.modelData.label
                                    horizontalAlignment: Text.AlignHCenter
                                    color: Theme.c.androidHomeStartTile.foreground
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeXs
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
