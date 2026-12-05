import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris

Rectangle {
	id: card

	required property MprisPlayer player
	readonly property bool playing: player?.playbackState === MprisPlaybackState.Playing
	readonly property int maxCoverSize: 128

	color: "#242426"
	radius: 14

	ColumnLayout {
		anchors.fill: parent
		anchors.margins: 7
		spacing: 6

		Rectangle {
			id: trackSurface
			Layout.fillHeight: true
			Layout.fillWidth: true
			radius: 11
			color: artPalette.coverColor
			readonly property color textColor: {
				function linear(channel) {
					return channel <= 0.04045 ? channel / 12.92 : Math.pow((channel + 0.055) / 1.055, 2.4)
				}
				const luminance = 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b)
				return luminance > 0.179 ? "#000000" : "#ffffff"
			}
			Behavior on color { ColorAnimation { duration: 180 } }

			ArtworkPalette { id: artPalette; artwork: cover.image }

			RowLayout {
				id: trackRow
				readonly property int coverSize: Math.min(card.maxCoverSize, height, Math.floor(width * 0.46))
				anchors.fill: parent
				anchors.margins: 10
				spacing: 10

				AlbumArt {
					id: cover
					Layout.preferredWidth: trackRow.coverSize
					Layout.preferredHeight: trackRow.coverSize
					source: card.player ? card.player.trackArtUrl : ""
					decodeWidth: card.maxCoverSize
				}

				ColumnLayout {
					Layout.fillWidth: true
					Layout.minimumWidth: 0
					spacing: 3

					Text {
						Layout.fillWidth: true
						text: card.player?.trackTitle || qsTr("Untitled track")
						textFormat: Text.PlainText
						color: trackSurface.textColor
						font.family: "Inter"
						font.pixelSize: 16
						font.weight: Font.Bold
						wrapMode: Text.Wrap
						maximumLineCount: 2
						elide: Text.ElideRight
					}
					Text {
						Layout.fillWidth: true
						text: card.player?.trackArtist || card.player?.trackAlbum || ""
						visible: text.length > 0
						textFormat: Text.PlainText
						color: trackSurface.textColor
						elide: Text.ElideRight
						font.family: "Inter"
						font.pixelSize: 12
					}
				}
			}
		}

		RowLayout {
			Layout.fillWidth: true
			spacing: 5

			IslandButton {
				Layout.fillWidth: true
				implicitHeight: 34
				text: qsTr("Previous track")
				glyph: "M3 3 H5 V13 H3 Z M13 3 L5 8 L13 13 Z"
				surface: "#303033"
				enabled: card.player?.canGoPrevious ?? false
				onClicked: card.player?.previous()
			}
			IslandButton {
				Layout.fillWidth: true
				implicitHeight: 34
				text: card.playing ? qsTr("Pause") : qsTr("Play")
				glyph: card.playing ? "M4 3 H7 V13 H4 Z M9 3 H12 V13 H9 Z" : "M4 2 L14 8 L4 14 Z"
				surface: "#3d3d40"
				enabled: card.playing ? card.player.canPause : (card.player?.canPlay ?? false)
				onClicked: {
					if (card.playing) card.player.pause()
					else card.player?.play()
				}
			}
			IslandButton {
				Layout.fillWidth: true
				implicitHeight: 34
				text: qsTr("Next track")
				glyph: "M11 3 H13 V13 H11 Z M3 3 L11 8 L3 13 Z"
				surface: "#303033"
				enabled: card.player?.canGoNext ?? false
				onClicked: card.player?.next()
			}
		}
	}
}
