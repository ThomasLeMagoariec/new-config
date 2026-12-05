import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T

T.AbstractButton {
	id: button

	required property string glyph
	property color surface: "transparent"
	implicitWidth: 28
	implicitHeight: 28
	hoverEnabled: true
	Accessible.name: text
	opacity: enabled ? 1 : 0.3

	background: Rectangle {
		radius: height / 2
		color: button.down ? "#505056" : button.hovered ? "#404044" : button.surface
	}

	contentItem: Item {
		Shape {
			anchors.centerIn: parent
			width: 16
			height: 16
			ShapePath {
				strokeWidth: -1
				fillColor: "#f6f6f8"
				PathSvg { path: button.glyph }
			}
		}
	}
}
