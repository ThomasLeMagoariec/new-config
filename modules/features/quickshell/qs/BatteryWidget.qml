import QtQuick
import QtQuick.Shapes
import Quickshell.Services.UPower

Item {
	id: root

	readonly property UPowerDevice battery: UPower.displayDevice
	readonly property bool ready: battery?.ready ?? false
	readonly property bool present: ready && battery.isPresent
	readonly property int percent: present ? Math.round(100 * Math.max(0, Math.min(1, battery.percentage))) : 0
	readonly property bool charging: present && battery.state === UPowerDeviceState.Charging
	readonly property color accent: charging ? "#5cdd89" : percent <= 15 ? "#ff817b" : "#dfdfe5"
	readonly property string stateLabel: {
		if (!present) return ready ? qsTr("No battery") : qsTr("Unavailable")
		switch (battery.state) {
		case UPowerDeviceState.Charging: return qsTr("Charging")
		case UPowerDeviceState.Discharging: return qsTr("On battery")
		case UPowerDeviceState.FullyCharged: return qsTr("Full")
		case UPowerDeviceState.Empty: return qsTr("Empty")
		case UPowerDeviceState.PendingCharge: return qsTr("Charge paused")
		case UPowerDeviceState.PendingDischarge: return qsTr("Standby")
		default: return qsTr("Battery")
		}
	}

	implicitWidth: label.implicitWidth + (present ? gauge.width + 6 : 0)
	implicitHeight: Math.max(label.implicitHeight, gauge.height)
	clip: true
	Accessible.role: Accessible.StaticText
	Accessible.name: present ? stateLabel + " · " + percent + "%" : stateLabel

	Text {
		id: label
		anchors.left: parent.left
		anchors.right: root.present ? gauge.left : parent.right
		anchors.rightMargin: root.present ? 6 : 0
		anchors.verticalCenter: parent.verticalCenter
		text: root.present ? root.percent + "%" : "—"
		horizontalAlignment: Text.AlignRight
		elide: Text.ElideLeft
		color: "#dedee4"
		font.family: "Inter"
		font.pixelSize: 14
		font.weight: Font.Medium
		font.features: { "tnum": 1 }
	}

	Item {
		id: gauge
		visible: root.present
		anchors.right: parent.right
		anchors.verticalCenter: parent.verticalCenter
		width: 25
		height: 12

		Rectangle {
			id: body
			width: 22
			height: parent.height
			radius: 3
			color: "transparent"
			border.width: 1
			border.color: "#96969e"

			Rectangle {
				x: 2
				y: 2
				width: (body.width - 4) * root.percent / 100
				height: body.height - 4
				radius: 1
				color: root.accent
			}

			Shape {
				visible: root.charging
				anchors.centerIn: parent
				width: 7
				height: 10
				ShapePath {
					strokeWidth: 1
					strokeColor: "#0b0b0d"
					fillColor: "#ffffff"
					PathSvg { path: "M 4.5 0.8 L 0.8 5.7 L 3.2 5.7 L 2.4 9.2 L 6.4 4.0 L 4.0 4.0 Z" }
				}
			}
		}

		Rectangle {
			anchors.right: parent.right
			anchors.verticalCenter: parent.verticalCenter
			width: 2
			height: 4
			radius: 1
			color: body.border.color
		}
	}
}
