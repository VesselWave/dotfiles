import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.ControlCenter.Widgets
import qs.Modules.Plugins
import qs.Services
import qs.Widgets

PluginComponent {
    id: root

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

    popoutWidth: 240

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
            headerText: "Exit node"
            detailsText: TailscaleService.connected ? "" : "Tailscale is disconnected"

            CcGroup {
                width: parent.width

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
