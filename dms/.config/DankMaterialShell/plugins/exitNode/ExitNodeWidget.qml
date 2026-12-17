import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.ControlCenter
import qs.Modules.ControlCenter.BuiltinPlugins
import qs.Modules.ControlCenter.Widgets
import qs.Modules.Plugins
import qs.Services
import qs.Widgets

PluginComponent {
    id: root

    // Shows DMS's own Tailscale panel (connection, LAN access, devices) instead of the short list.
    property bool showPanel: false
    readonly property var exitNode: TailscaleService.currentExitNode
    readonly property color pillColor: exitNode ? Theme.primary : Theme.widgetIconColor
    readonly property var choices: [
        {
            "id": "",
            "name": "None",
            "online": true
        }
    ].concat(TailscaleService.exitNodeOptions.map(p => ({
                "id": p.id,
                "name": p.hostname,
                "online": p.online
            })))

    function select(id) {
        TailscaleService.setExitNode(id, null);
        closePopout();
    }

    Ref {
        service: TailscaleService
    }

    onInteractionActiveChanged: {
        if (!interactionActive)
            showPanel = false;
    }

    Loader {
        id: tailscaleWidget
        active: root.showPanel
        visible: false
        sourceComponent: TailscaleWidget {}
        onLoaded: TailscaleService.refresh(null)
    }

    popoutWidth: showPanel ? 420 : 240

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingXS
            opacity: TailscaleService.connected ? 1 : 0.5

            DIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: "alt_route"
                size: root.iconSize
                color: root.pillColor
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.exitNode !== null
                text: root.exitNode?.hostname ?? ""
                font.pixelSize: root.textSize
                color: root.pillColor
            }
        }
    }

    verticalBarPill: Component {
        DIcon {
            name: "alt_route"
            size: root.iconSize
            color: root.pillColor
            opacity: TailscaleService.connected ? 1 : 0.5
        }
    }

    popoutContent: Component {
        PopoutComponent {
            headerText: root.showPanel ? "Tailscale" : "Exit node"
            detailsText: TailscaleService.connected || root.showPanel ? "" : "Tailscale is disconnected"
            headerActions: DActionButton {
                iconName: root.showPanel ? "arrow_back" : "device_hub"
                iconColor: Theme.surfaceText
                Accessible.name: root.showPanel ? "Back to exit nodes" : "Open Tailscale panel"
                onClicked: root.showPanel = !root.showPanel
            }

            Loader {
                width: parent.width
                height: CcMetrics.detailHeightList
                visible: root.showPanel
                sourceComponent: tailscaleWidget.item?.ccDetailContent ?? null
            }

            CcGroup {
                width: parent.width
                visible: !root.showPanel

                Repeater {
                    model: root.choices

                    CcListRow {
                        required property var modelData

                        title: modelData.name
                        subtitle: modelData.online ? "" : "Offline"
                        active: (root.exitNode?.id ?? "") === modelData.id
                        enabled: TailscaleService.connected && (modelData.online || active)
                        clickable: true
                        Accessible.role: Accessible.RadioButton
                        Accessible.checkable: true
                        Accessible.checked: active
                        onClicked: root.select(modelData.id)

                        DIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: parent !== null && active
                            name: "check"
                            size: Theme.iconSizeSmall
                            color: Theme.primary
                        }
                    }
                }
            }
        }
    }
}
