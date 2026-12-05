import QtQuick
import Quickshell.Services.Mpris

Item {
	id: preview

	required property MprisPlayer player

	implicitHeight: 52
	implicitWidth: 10 + cover.width + 12 + Math.min(title.implicitWidth, 280) + 18

	AlbumArt {
		id: cover
		anchors.left: parent.left
		anchors.leftMargin: 10
		anchors.verticalCenter: parent.verticalCenter
		width: 36
		height: width
		source: preview.visible && preview.player ? preview.player.trackArtUrl : ""
	}

	Text {
		id: title
		anchors.left: cover.right
		anchors.leftMargin: 12
		anchors.right: parent.right
		anchors.rightMargin: 18
		anchors.verticalCenter: parent.verticalCenter
		text: preview.player?.trackTitle || qsTr("Now playing")
		textFormat: Text.PlainText
		elide: Text.ElideRight
		color: "#fafafa"
		font.family: "Inter"
		font.pixelSize: 15
		font.weight: Font.DemiBold
	}
}
