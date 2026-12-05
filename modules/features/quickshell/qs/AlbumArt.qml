import QtQuick

Rectangle {
	id: cover

	required property url source
	readonly property alias image: artwork
	property int decodeWidth: Math.ceil(width)
	radius: 8
	color: "#d8d3df"

	Text {
		anchors.centerIn: parent
		text: "♪"
		color: "#564b62"
		font.pixelSize: Math.min(28, Math.round(cover.height / 2))
		visible: artwork.status !== Image.Ready
	}

	Image {
		id: artwork
		anchors.fill: parent
		source: cover.source
		sourceSize.width: Math.ceil(cover.decodeWidth * Screen.devicePixelRatio)
		fillMode: Image.PreserveAspectCrop
		asynchronous: true
		visible: status === Image.Ready
	}
}
