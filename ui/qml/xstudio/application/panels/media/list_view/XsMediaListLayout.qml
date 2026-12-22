// SPDX-License-Identifier: Apache-2.0
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

import xStudio 1.0
import "."

Item {

    id: root

    property var scrollPosition: verticalScroll.position
    property var scrollPressed: verticalScroll.pressed

    Rectangle{ id: resultsBg
        anchors.fill: parent
        color: XsStyleSheet.panelBgColor
        z: -1
    }
    XsLabel {
        anchors.fill: parent
        visible: !mediaList.count
        text: 'Click the "+" button or drop files/folders here to add Media'
        color: XsStyleSheet.hintColor
        font.pixelSize: XsStyleSheet.fontSize*1.2
        font.weight: Font.Medium
    }

    Flickable {

        id: flick
        anchors.fill: parent
        contentWidth: Math.max(titleBar.barWidth, width)
        interactive: false

        ScrollBar.horizontal: XsScrollBar {
            id: scrollbar
            height: 10
            orientation: Qt.Horizontal
            visible: flick.width < flick.contentWidth
        }

        // Sideways trackpad swipes and horizontal mouse wheels scroll the
        // columns, at the system's speed and with its momentum. (The flickable
        // stays non-interactive so that dragging in the list still selects and
        // drags media; the vertical list passes sideways scrolling up to here.)
        WheelHandler {
            parent: flick  // the visible area, not the content
            orientation: Qt.Horizontal
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            target: null
            onWheel: (event) => {
                let dx = event.pixelDelta.x
                if (dx == 0)
                    dx = event.angleDelta.x / 120 * Qt.styleHints.wheelScrollLines * 24
                const maxX = flick.contentWidth - flick.width
                if (dx == 0 || maxX <= 0)
                    return
                flick.contentX = Math.max(0, Math.min(maxX, flick.contentX - dx))
            }
        }

        ColumnLayout {

            id: layout
            spacing: 0
            height: root.height
            width: parent.width

            XsMediaHeader{
                id: titleBar
                Layout.fillWidth: true
                Layout.preferredHeight: XsStyleSheet.widgetStdHeight
            }

            XsMediaList {
                id: mediaList
                Layout.fillWidth: true
                Layout.fillHeight: true
                itemRowHeight: rowHeight

                property var yPos: visibleArea.yPosition
                onYPosChanged: {
                    if (!verticalScroll.pressed) {
                        verticalScroll.position = yPos
                    }
                }

                property var heightRatio: visibleArea.heightRatio
                onHeightRatioChanged: {
                    verticalScroll.size = heightRatio
                }

                property var scrollPositionTracker: scrollPosition
                onScrollPositionTrackerChanged: {
                    if (scrollPressed) {
                        contentY = (scrollPosition * contentHeight) + originY
                    }
                }

            }

        }
    }

    XsScrollBar {
        id: verticalScroll
        width: 10
        anchors.bottom: parent.bottom
        anchors.top: parent.top
        anchors.right: parent.right
        orientation: Qt.Vertical
        anchors.topMargin: titleBar.height
        visible: mediaList.height < mediaList.contentHeight
    }

}
