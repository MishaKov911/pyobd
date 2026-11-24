import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    id: root
    spacing: 12

    Rectangle {
        Layout.fillWidth: true
        Layout.margins: 18
        Layout.bottomMargin: 0
        Layout.preferredHeight: 188
        radius: 14
        color: "white"
        border.color: "#dce3ec"

        GridLayout {
            anchors.fill: parent
            anchors.margins: 18
            columns: 4
            columnSpacing: 14
            rowSpacing: 10

            Label { text: "Concern"; font.bold: true; color: "#172033" }
            ComboBox {
                id: concernBox
                Layout.fillWidth: true
                model: appModel.smartScanIssues
                textRole: "name"
                valueRole: "id"
                enabled: !appModel.smartScanActive
                currentIndex: indexOfValue(appModel.smartScanIssueID)
                onActivated: appModel.select_smart_scan_issue(currentValue)
            }
            Label { text: "Test"; font.bold: true; color: "#172033" }
            ComboBox {
                Layout.preferredWidth: 150
                model: ["Idle", "Drive"]
                enabled: !appModel.smartScanActive
                currentIndex: appModel.smartScanMode === "Idle" ? 0 : 1
                onActivated: appModel.set_smart_scan_mode(currentText)
            }

            Label { text: "Duration"; font.bold: true; color: "#172033" }
            ComboBox {
                id: durationBox
                Layout.preferredWidth: 180
                model: [
                    { label: "5 minutes", value: 5 },
                    { label: "10 minutes", value: 10 },
                    { label: "15 minutes", value: 15 },
                    { label: "20 minutes", value: 20 },
                    { label: "30 minutes", value: 30 },
                    { label: "Continuous", value: 0 }
                ]
                textRole: "label"
                valueRole: "value"
                enabled: !appModel.smartScanActive
                currentIndex: indexOfValue(appModel.smartScanDuration)
                onActivated: appModel.set_smart_scan_duration(Number(currentValue))
            }
            Label { text: "Vehicle"; font.bold: true; color: "#172033" }
            RowLayout {
                Layout.fillWidth: true
                Label {
                    text: appModel.smartScanVehicleName || "No vehicle profile selected"
                    color: appModel.smartScanVehicleName ? "#172033" : "#b45309"
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                Button { text: "Profiles"; onClicked: appModel.select_page("Vehicles") }
            }

            Label {
                text: appModel.smartScanDescription
                color: "#64748b"
                wrapMode: Text.Wrap
                Layout.columnSpan: 4
                Layout.fillWidth: true
            }

            RowLayout {
                Layout.columnSpan: 4
                Layout.fillWidth: true
                Label {
                    text: appModel.smartScanMode === "Drive" ? "Configure before driving. Do not adjust the scan while the vehicle is moving." : "Start with the vehicle safely parked and the engine at idle."
                    color: appModel.smartScanMode === "Drive" ? "#b45309" : "#64748b"
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                }
                Label { text: appModel.smartScanRemainingText; color: "#2878f0"; font.bold: true }
                Button {
                    text: appModel.smartScanActive ? "Stop scan" : "Start scan"
                    highlighted: !appModel.smartScanActive
                    onClicked: appModel.smartScanActive ? appModel.stop_smart_scan() : appModel.start_smart_scan()
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 18
        Layout.rightMargin: 18
        Label { text: "Recommended PIDs"; font.pixelSize: 20; font.bold: true; color: "#172033" }
        Label { text: appModel.smartScanStatus; color: "#64748b"; Layout.fillWidth: true; elide: Text.ElideRight }
        Button { text: "Reset recommendations"; enabled: !appModel.smartScanActive; onClicked: appModel.reset_smart_scan_pids() }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.leftMargin: 18
        Layout.rightMargin: 18
        Layout.preferredHeight: 38
        color: "#e7edf5"
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            Item { Layout.preferredWidth: 32 }
            Label { text: "PID"; Layout.preferredWidth: 70; font.bold: true; color: "#64748b" }
            Label { text: "Sensor"; Layout.fillWidth: true; font.bold: true; color: "#64748b" }
            Label { text: "Role"; Layout.preferredWidth: 90; font.bold: true; color: "#64748b" }
            Label { text: "Current"; Layout.preferredWidth: 115; font.bold: true; color: "#64748b" }
            Label { text: "Availability"; Layout.preferredWidth: 110; font.bold: true; color: "#64748b" }
            Label { text: "Vehicle range"; Layout.preferredWidth: 270; font.bold: true; color: "#64748b" }
        }
    }

    ListView {
        id: pidList
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 0
        Layout.leftMargin: 18
        Layout.rightMargin: 18
        Layout.bottomMargin: 18
        clip: true
        spacing: 1
        model: appModel.smartScanPIDRows
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AlwaysOn }

        delegate: Rectangle {
            required property int index
            required property var modelData
            width: pidList.width
            height: 72
            color: index % 2 ? "#f8fafc" : "white"
            border.color: "#e7edf5"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                CheckBox {
                    Layout.preferredWidth: 32
                    checked: modelData.selected
                    enabled: !appModel.smartScanActive && (!appModel.connected || modelData.supported)
                    onClicked: appModel.toggle_smart_scan_pid(modelData.pid)
                }
                Label { text: modelData.pid; Layout.preferredWidth: 70; color: "#64748b" }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Label { text: modelData.name; Layout.fillWidth: true; font.bold: true; color: "#172033"; elide: Text.ElideRight }
                    Label { text: modelData.reason; Layout.fillWidth: true; color: "#64748b"; elide: Text.ElideRight }
                }
                Label { text: modelData.role; Layout.preferredWidth: 90; color: modelData.role === "Essential" ? "#1d4ed8" : "#64748b"; font.bold: modelData.role === "Essential" }
                ColumnLayout {
                    Layout.preferredWidth: 115
                    spacing: 2
                    Label { text: modelData.value + (modelData.unit ? " " + modelData.unit : ""); font.bold: true; color: "#172033"; elide: Text.ElideRight }
                    Label { text: modelData.rangeStatus; color: modelData.rangeStatus === "In range" ? "#16834b" : "#b45309"; font.pixelSize: 11 }
                }
                Label { text: modelData.supportText; Layout.preferredWidth: 110; color: modelData.supported ? "#16834b" : "#64748b" }
                RowLayout {
                    Layout.preferredWidth: 270
                    TextField { id: minimumField; Layout.preferredWidth: 78; placeholderText: "Min"; text: modelData.minimum; enabled: !appModel.smartScanActive }
                    Label { text: "to"; color: "#64748b" }
                    TextField { id: maximumField; Layout.preferredWidth: 78; placeholderText: "Max"; text: modelData.maximum; enabled: !appModel.smartScanActive }
                    Button { text: "Save"; enabled: !appModel.smartScanActive; onClicked: appModel.save_smart_scan_range(modelData.pid, minimumField.text, maximumField.text) }
                }
            }
        }
    }
}
