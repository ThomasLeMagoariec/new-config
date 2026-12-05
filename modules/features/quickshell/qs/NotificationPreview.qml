import QtQuick
import QtQuick.Shapes

Item {
	id: preview

	required property var notification
	implicitHeight: 52
	implicitWidth: 10 + badge.width + 12 + Math.min(Math.max(app.implicitWidth, title.implicitWidth), 280) + 18

	Rectangle {
		id: badge
		anchors.left: parent.left
		anchors.leftMargin: 10
		anchors.verticalCenter: parent.verticalCenter
		width: 36
		height: 36
		radius: 10
		color: "#393346"

		Shape {
			anchors.centerIn: parent
			width: 20
			height: 20
			ShapePath {
				strokeWidth: -1
				fillColor: "#e5d6fa"
				PathSvg { path: "M10 1.8 C6.4 1.8 4.2 4.5 4.2 8 V11 L2.4 14 V15.3 H17.6 V14 L15.8 11 V8 C15.8 4.5 13.6 1.8 10 1.8 Z M7.6 16.5 H12.4 C12 19 8 19 7.6 16.5 Z" }
			}
		}
	}

	Column {
		anchors.left: badge.right
		anchors.leftMargin: 12
		anchors.right: parent.right
		anchors.rightMargin: 18
		anchors.verticalCenter: parent.verticalCenter
		spacing: 1

		Text {
			id: app
			width: parent.width
			text: (preview.notification?.app ?? "").replace(/\s+/g, " ").trim()
			visible: text.length > 0 && text !== title.text
			textFormat: Text.PlainText
			elide: Text.ElideRight
			color: "#c5c5ce"
			font.family: "Inter"
			font.pixelSize: 11
		}
		Text {
			id: title
			width: parent.width
			text: (preview.notification?.title ?? "").replace(/\s+/g, " ").trim()
			textFormat: Text.PlainText
			elide: Text.ElideRight
			color: "#fafafa"
			font.family: "Inter"
			font.pixelSize: 15
			font.weight: Font.DemiBold
		}
	}
}
