pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

ListView {
	id: stack
	required property CountdownTimers timers
	width: count ? 160 : 0
	height: Math.min(contentHeight, 220)
	spacing: 5
	clip: true
	model: timers.entries
	delegate: Rectangle {
		id: pill
		required property int index
		required property real deadline
		required property int minutes
		width: stack.width
		height: 38
		radius: 18
		color: "#f31e1c20"
		border.color: "#695238"
		Shape {
			x: 10; anchors.verticalCenter: parent.verticalCenter
			width: 22; height: 22
			ShapePath {
				strokeWidth: 2; strokeColor: "#674e35"; fillColor: "transparent"
				PathAngleArc { centerX: 11; centerY: 11; radiusX: 9; radiusY: 9; startAngle: -90; sweepAngle: 360 }
			}
			ShapePath {
				strokeWidth: 2; strokeColor: "#ffba6c"; fillColor: "transparent"; capStyle: ShapePath.RoundCap
				PathAngleArc {
					centerX: 11; centerY: 11; radiusX: 9; radiusY: 9; startAngle: -90
					sweepAngle: 360 * Math.max(0, Math.min(1, (pill.deadline - stack.timers.now) / (pill.minutes * 60000)))
				}
			}
			ShapePath {
				strokeWidth: 1.4; strokeColor: "#ffc583"; fillColor: "transparent"; capStyle: ShapePath.RoundCap
				PathSvg { path: "M11 6 V11 L14 13" }
			}
		}
		Text {
			anchors.left: parent.left
			anchors.leftMargin: 40
			anchors.verticalCenter: parent.verticalCenter
			text: stack.timers.remaining(pill.deadline)
			color: "#ffb54d"
			font.family: "Inter"
			font.pixelSize: 15
			font.weight: Font.DemiBold
		}
		IslandButton {
			anchors.right: parent.right
			anchors.rightMargin: 5
			anchors.verticalCenter: parent.verticalCenter
			text: qsTr("Dismiss %1 minute timer").arg(pill.minutes)
			glyph: "M4 3 L8 7 L12 3 L13 4 L9 8 L13 12 L12 13 L8 9 L4 13 L3 12 L7 8 L3 4 Z"
			onClicked: stack.timers.entries.remove(pill.index)
		}
	}
}
