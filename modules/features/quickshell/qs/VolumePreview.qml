import QtQuick
import QtQuick.Shapes

Item {
	id: preview

	required property int percent
	required property bool muted
	implicitWidth: 250
	implicitHeight: 52
	Accessible.name: muted ? qsTr("Output muted") : qsTr("Volume %1%").arg(percent)

	Shape {
		id: speaker
		anchors.left: parent.left
		anchors.leftMargin: 16
		anchors.verticalCenter: parent.verticalCenter
		width: 22
		height: 20
		ShapePath {
			fillColor: "#f6f6f8"
			strokeWidth: -1
			PathSvg { path: "M1 7 H5 L11 2 V18 L5 13 H1 Z" }
		}
		ShapePath {
			fillColor: "transparent"
			strokeColor: "#f6f6f8"
			strokeWidth: 1.8
			capStyle: ShapePath.RoundCap
			PathSvg {
				path: preview.muted ? "M15 7 L21 13 M21 7 L15 13"
					: preview.percent === 0 ? ""
					: preview.percent < 50 ? "M14 6 Q18 10 14 14"
					: "M14 6 Q18 10 14 14 M17 3 Q24 10 17 17"
			}
		}
	}

	Rectangle {
		id: track
		anchors.left: speaker.right
		anchors.leftMargin: 12
		anchors.right: label.left
		anchors.rightMargin: 10
		anchors.verticalCenter: parent.verticalCenter
		height: 6
		radius: 3
		color: "#39393d"
		Rectangle {
			width: track.width * (preview.muted ? 0 : Math.min(preview.percent / 100, 1))
			height: track.height
			radius: track.radius
			color: "#c6a0f6"
			Behavior on width { NumberAnimation { duration: 85; easing.type: Easing.OutCubic } }
		}
	}

	Text {
		id: label
		anchors.right: parent.right
		anchors.rightMargin: 16
		anchors.verticalCenter: parent.verticalCenter
		width: Math.max(42, implicitWidth)
		horizontalAlignment: Text.AlignRight
		text: preview.muted ? qsTr("Muted") : qsTr("%1%").arg(preview.percent)
		color: "#fafafa"
		font.family: "Inter"
		font.pixelSize: 14
		font.weight: Font.DemiBold
	}
}
