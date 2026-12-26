pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

AbstractBackgroundWidget {
    id: root

    configEntryName: "sysHealth"
    needsColText: false
    visibleWhenLocked: false

    property real memUsedGb: 0
    property real memTotalGb: 15.0
    property int memPct: 0
    property real zramUsedGb: 0
    property real zramTotalGb: 8.0
    property real swapFileUsedGb: 0
    property real swapFileTotalGb: 6.0
    property real rootUsedGb: 0
    property real rootAvailGb: 0
    property real rootTotalGb: 89.0
    property int rootPct: 0
    property real wsUsedGb: 0
    property real wsAvailGb: 0
    property real wsTotalGb: 0
    property int wsPct: 0
    property real dataUsedGb: 0
    property real dataAvailGb: 0
    property real dataTotalGb: 0
    property int dataPct: 0
    property int cpuTemp: 0
    property string gpuPower: "unknown"
    property string powerProfile: "balanced"

    readonly property bool gpuSleeping: gpuPower === "suspended"

    implicitWidth: 310
    implicitHeight: cardColumn.implicitHeight + 24

    Behavior on implicitHeight {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }

    function refreshStats() {
        if (probeProc.running) return;
        const scriptPath = FileUtils.trimFileProtocol(`${Directories.scriptPath}/coding/sys-health.py`);
        probeProc.command = ["python3", scriptPath];
        probeProc.running = true;
    }

    function openBtop() {
        Quickshell.execDetached(["kitty", "-1", "--class", "btop_monitor", "-e", "btop"]);
    }

    function cleanSafeCaches() {
        Quickshell.execDetached([
            "bash", "-c",
            "rm -rf /home/Shuu/.cache/google-chrome/* /home/Shuu/.cache/gnome-software/* && notify-send -u low -t 2500 -i user-trash-symbolic -a 'Arch Health' 'Cache Cleaned' 'Browser & GNOME Software caches cleared cleanly.'"
        ]);
        delayedRefreshTimer.restart();
    }

    Timer {
        id: pollTimer
        interval: 30000
        running: Config.options.background.widgets.sysHealth.enable && root.pollingActive
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshStats()
    }

    Timer {
        id: delayedRefreshTimer
        interval: 900
        repeat: false
        onTriggered: root.refreshStats()
    }

    Process {
        id: probeProc
        stdout: StdioCollector {
            id: healthCollector
            onStreamFinished: {
                const raw = healthCollector.text.trim();
                if (raw.length === 0) return;
                try {
                    const d = JSON.parse(raw);
                    root.memUsedGb = d.memUsedGb ?? 0;
                    root.memTotalGb = d.memTotalGb ?? 15.0;
                    root.memPct = d.memPct ?? 0;
                    root.zramUsedGb = d.zramUsedGb ?? 0;
                    root.zramTotalGb = d.zramTotalGb ?? 8.0;
                    root.swapFileUsedGb = d.swapFileUsedGb ?? 0;
                    root.swapFileTotalGb = d.swapFileTotalGb ?? 6.0;
                    root.rootUsedGb = d.rootUsedGb ?? 0;
                    root.rootAvailGb = d.rootAvailGb ?? 0;
                    root.rootTotalGb = d.rootTotalGb ?? 89.0;
                    root.rootPct = d.rootPct ?? 0;
                    root.wsUsedGb = d.wsUsedGb ?? 0;
                    root.wsAvailGb = d.wsAvailGb ?? 0;
                    root.wsTotalGb = d.wsTotalGb ?? 0;
                    root.wsPct = d.wsPct ?? 0;
                    root.dataUsedGb = d.dataUsedGb ?? 0;
                    root.dataAvailGb = d.dataAvailGb ?? 0;
                    root.dataTotalGb = d.dataTotalGb ?? 0;
                    root.dataPct = d.dataPct ?? 0;
                    root.cpuTemp = d.cpuTemp ?? 0;
                    root.gpuPower = d.gpuPower ?? "unknown";
                    root.powerProfile = d.powerProfile ?? "balanced";
                } catch (e) {}
            }
        }
    }

    StyledRectangularShadow {
        target: cardBackground
    }

    Rectangle {
        id: cardBackground
        anchors.fill: parent
        radius: Appearance.rounding.large
        color: ColorUtils.transparentize(Appearance.colors.colLayer0Base, 0.24)
        border.width: 1
        border.color: ColorUtils.transparentize(Appearance.colors.colOutlineVariant, 0.45)

        ColumnLayout {
            id: cardColumn
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 12
            }
            spacing: 8

            // Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                MaterialSymbol {
                    iconSize: 18
                    text: "monitor_heart"
                    color: Appearance.colors.colPrimary
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Arch Health")
                    color: Appearance.colors.colOnLayer0
                    elide: Text.ElideRight
                    font {
                        family: Appearance.font.family.title
                        pixelSize: Appearance.font.pixelSize.normal
                        weight: Font.DemiBold
                    }
                }

                Rectangle {
                    implicitWidth: d3Text.implicitWidth + 10
                    implicitHeight: 20
                    radius: Appearance.rounding.full
                    color: root.gpuSleeping
                        ? ColorUtils.transparentize(Appearance.m3colors.m3successContainer, 0.2)
                        : ColorUtils.transparentize(Appearance.colors.colPrimaryContainer, 0.2)

                    StyledText {
                        id: d3Text
                        anchors.centerIn: parent
                        text: root.gpuSleeping ? "RTX Sleep" : `RTX ${root.gpuPower}`
                        color: root.gpuSleeping
                            ? Appearance.m3colors.m3onSuccessContainer
                            : Appearance.colors.colOnPrimaryContainer
                        font {
                            family: Appearance.font.family.monospace
                            pixelSize: Appearance.font.pixelSize.smallest - 1
                            weight: Font.DemiBold
                        }
                    }
                }

                IconPillButton {
                    iconName: "refresh"
                    onClicked: root.refreshStats()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: ColorUtils.transparentize(Appearance.colors.colOutlineVariant, 0.55)
            }

            // RAM Meter (exact MemTotal - MemAvailable matching free/btop)
            MeterRow {
                Layout.fillWidth: true
                label: "RAM"
                valueText: `${root.memUsedGb.toFixed(1)} / ${root.memTotalGb.toFixed(1)} GB (${root.memPct}%)`
                pct: root.memPct
                warnThreshold: 80
            }

            // Root Disk Meter
            MeterRow {
                Layout.fillWidth: true
                label: "Root /"
                valueText: `${root.rootAvailGb.toFixed(1)} GB free (${root.rootPct}%)`
                pct: root.rootPct
                warnThreshold: 85
            }

            // Workspace Partition Meter
            MeterRow {
                Layout.fillWidth: true
                label: "Workspace"
                valueText: `${root.wsAvailGb.toFixed(1)} GB free (${root.wsPct}%)`
                pct: root.wsPct
                warnThreshold: 85
            }

            // Data Partition Meter
            MeterRow {
                Layout.fillWidth: true
                label: "Data"
                valueText: `${root.dataAvailGb.toFixed(1)} GB free (${root.dataPct}%)`
                pct: root.dataPct
                warnThreshold: 85
            }

            // Swap + CPU + Profile chips
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                StatChip {
                    Layout.fillWidth: true
                    text: `zram ${root.zramUsedGb.toFixed(1)}/${root.zramTotalGb.toFixed(0)}G`
                }

                StatChip {
                    Layout.fillWidth: true
                    text: `nvme ${root.swapFileUsedGb.toFixed(1)}/${root.swapFileTotalGb.toFixed(0)}G`
                }

                StatChip {
                    Layout.fillWidth: false
                    text: `${root.cpuTemp}°C • ${root.powerProfile}`
                }
            }

            // Quick Actions
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                uniformCellSizes: true

                ActionPill {
                    Layout.fillWidth: true
                    iconName: "cleaning_services"
                    label: Translation.tr("Clean Cache")
                    onClicked: root.cleanSafeCaches()
                }

                ActionPill {
                    Layout.fillWidth: true
                    iconName: "terminal"
                    label: Translation.tr("Open btop")
                    onClicked: root.openBtop()
                }
            }
        }
    }

    component MeterRow: ColumnLayout {
        id: mRow
        required property string label
        required property string valueText
        required property int pct
        property int warnThreshold: 80

        spacing: 3

        RowLayout {
            Layout.fillWidth: true
            StyledText {
                text: mRow.label
                color: Appearance.colors.colOnLayer1
                font {
                    pixelSize: Appearance.font.pixelSize.smallest
                    weight: Font.DemiBold
                }
            }
            Item { Layout.fillWidth: true }
            StyledText {
                text: mRow.valueText
                color: mRow.pct >= mRow.warnThreshold
                    ? Appearance.colors.colError
                    : Appearance.colors.colSubtext
                font {
                    family: Appearance.font.family.monospace
                    pixelSize: Appearance.font.pixelSize.smallest - 1
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 6
            radius: Appearance.rounding.full
            color: ColorUtils.transparentize(Appearance.colors.colLayer1Base, 0.35)

            Rectangle {
                height: parent.height
                width: parent.width * Math.max(0.02, Math.min(1, mRow.pct / 100.0))
                radius: parent.radius
                color: mRow.pct >= mRow.warnThreshold
                    ? Appearance.colors.colError
                    : Appearance.colors.colPrimary

                Behavior on width {
                    animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                }
            }
        }
    }

    component StatChip: Rectangle {
        id: chip
        required property string text
        implicitWidth: chipLabel.implicitWidth + 12
        implicitHeight: 22
        radius: Appearance.rounding.small
        color: ColorUtils.transparentize(Appearance.colors.colLayer1Base, 0.45)
        border.width: 1
        border.color: ColorUtils.transparentize(Appearance.colors.colOutlineVariant, 0.6)

        StyledText {
            id: chipLabel
            anchors.centerIn: parent
            text: chip.text
            color: Appearance.colors.colOnLayer1
            font {
                family: Appearance.font.family.monospace
                pixelSize: Appearance.font.pixelSize.smallest - 1
            }
        }
    }

    component ActionPill: Rectangle {
        id: act
        required property string iconName
        required property string label
        signal clicked()

        implicitHeight: 28
        radius: Appearance.rounding.normal
        color: actMouse.containsMouse
            ? ColorUtils.transparentize(Appearance.colors.colPrimaryContainer, 0.25)
            : ColorUtils.transparentize(Appearance.colors.colLayer1Base, 0.38)
        border.width: 1
        border.color: ColorUtils.transparentize(Appearance.colors.colOutlineVariant, 0.55)

        RowLayout {
            anchors.centerIn: parent
            spacing: 5
            MaterialSymbol {
                iconSize: 14
                text: act.iconName
                color: actMouse.containsMouse ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
            }
            StyledText {
                text: act.label
                color: actMouse.containsMouse ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
                font {
                    pixelSize: Appearance.font.pixelSize.smallest
                    weight: Font.Medium
                }
            }
        }

        MouseArea {
            id: actMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: act.clicked()
        }
    }

    component IconPillButton: Rectangle {
        id: btn
        required property string iconName
        signal clicked()

        width: 24
        height: 24
        radius: Appearance.rounding.full
        color: btnMouse.containsMouse
            ? ColorUtils.transparentize(Appearance.colors.colLayer2Hover, 0.1)
            : "transparent"

        MaterialSymbol {
            anchors.centerIn: parent
            iconSize: 15
            text: btn.iconName
            color: btnMouse.containsMouse ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
        }

        MouseArea {
            id: btnMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }
}
