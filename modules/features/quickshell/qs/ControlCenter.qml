pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import QtQuick.Controls.Basic as C
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Mpris

Rectangle {
	id: panel
	required property OutputVolume output
	required property MprisPlayer player
	required property CountdownTimers timers
	property int minutes: 5
	implicitWidth: 350
	implicitHeight: body.implicitHeight + 28
	radius: 26
	border.color: "#657d8496"
	gradient: Gradient {
		GradientStop { position: 0; color: "#f1384152" }
		GradientStop { position: 0.55; color: "#f02a2e39" }
		GradientStop { position: 1; color: "#f020222a" }
	}

	component Label: Text {
		color: "#f4f4f7"
		font.family: "Inter"
		font.pixelSize: 14
		font.weight: Font.DemiBold
	}
	component Tile: Rectangle {
		radius: 18
		color: "#555c6878"
		border.color: "#41647083"
	}
	component RadioTile: C.AbstractButton {
		id: radio
		required property bool powered
		required property string glyph
		padding: 10
		Layout.fillWidth: true
		Layout.minimumWidth: 0
		Layout.preferredWidth: 150
		Layout.preferredHeight: 55
		background: Tile { color: radio.hovered ? "#86616d80" : "#63576375"; radius: 28 }
		contentItem: RowLayout {
			spacing: 8
			Rectangle {
				implicitWidth: 33; implicitHeight: 33; radius: 17
				color: radio.powered ? "#f5faff" : "#49505e"
				Shape {
					anchors.centerIn: parent
					width: 20; height: 20
					ShapePath {
						fillColor: "transparent"; strokeColor: radio.powered ? "#137dff" : "#cdd2dc"; strokeWidth: 2
						capStyle: ShapePath.RoundCap
						PathSvg { path: radio.glyph }
					}
				}
			}
			Column {
				Layout.fillWidth: true
				Label { text: radio.text; font.pixelSize: 13 }
				Text { text: !radio.enabled ? qsTr("Unavailable") : radio.powered ? qsTr("On") : qsTr("Off"); color: "#c5cad6"; font.pixelSize: 11 }
			}
		}
	}
	ColumnLayout {
		id: body
		anchors { top: parent.top; left: parent.left; right: parent.right; margins: 14 }
		spacing: 9
		Label { text: qsTr("Control Center"); Layout.leftMargin: 5; Layout.bottomMargin: 3; font.pixelSize: 19 }
		RowLayout {
			Layout.fillWidth: true
			spacing: 8
			GridLayout {
				Layout.fillWidth: true
				Layout.preferredWidth: 154
				columns: panel.player ? 1 : 2
				columnSpacing: 7; rowSpacing: 7
				RadioTile {
					text: qsTr("Wi-Fi"); glyph: "M2 7 Q10 0 18 7 M5 10 Q10 5 15 10 M8 13 Q10 11 12 13 M10 16 h0.1"
					enabled: Networking.wifiHardwareEnabled
					powered: Networking.wifiEnabled
					onClicked: Networking.wifiEnabled = !powered
				}
				RadioTile {
					text: qsTr("Bluetooth"); glyph: "M5 5 L15 14 L10 18 V2 L15 6 L5 15"
					enabled: !!Bluetooth.defaultAdapter
					powered: Bluetooth.defaultAdapter?.enabled ?? false
					onClicked: Bluetooth.defaultAdapter.enabled = !powered
				}
			}
			Tile {
				visible: !!panel.player
				Layout.fillWidth: true
				Layout.preferredWidth: 154
				Layout.fillHeight: true
				AlbumArt {
					id: cover
					x: 12; y: 9; width: 30; height: 30
					source: panel.player?.trackArtUrl ?? ""
				}
				Column {
					anchors { left: parent.left; right: parent.right; margins: 12; top: cover.bottom; topMargin: 4 }
					Label { width: parent.width; text: panel.player?.trackTitle || qsTr("Media"); textFormat: Text.PlainText; elide: Text.ElideRight; font.pixelSize: 13 }
					Text { width: parent.width; text: panel.player?.trackArtist ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; color: "#c5cad6"; font.pixelSize: 11 }
				}
				Row {
					anchors { bottom: parent.bottom; bottomMargin: 4; horizontalCenter: parent.horizontalCenter }
					spacing: 6
					IslandButton { text: qsTr("Previous"); glyph: "M3 3 H5 V13 H3 Z M13 3 L5 8 L13 13 Z"; enabled: panel.player?.canGoPrevious ?? false; onClicked: panel.player.previous() }
					IslandButton {
						readonly property bool playing: panel.player?.playbackState === MprisPlaybackState.Playing
						text: playing ? qsTr("Pause") : qsTr("Play")
						glyph: playing ? "M4 3 H7 V13 H4 Z M9 3 H12 V13 H9 Z" : "M4 2 L14 8 L4 14 Z"
						enabled: playing ? panel.player.canPause : !!panel.player?.canPlay
						onClicked: playing ? panel.player.pause() : panel.player.play()
					}
					IslandButton { text: qsTr("Next"); glyph: "M11 3 H13 V13 H11 Z M3 3 L11 8 L3 13 Z"; enabled: panel.player?.canGoNext ?? false; onClicked: panel.player.next() }
				}
			}
		}
		Tile {
			Layout.fillWidth: true
			implicitHeight: 76
			Label { x: 15; y: 10; text: qsTr("Sound") }
			Text { anchors { right: parent.right; rightMargin: 15 } y: 11; color: "#cbd2de"; font.pixelSize: 12; text: !panel.output.audio ? "—" : panel.output.muted ? qsTr("Muted") : panel.output.percent + "%" }
			RowLayout {
				anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 10 }
				IslandButton {
					text: panel.output.muted ? qsTr("Unmute") : qsTr("Mute")
					glyph: "M1 6 H4 L9 2 V14 L4 10 H1 Z " + (panel.output.muted ? "M11 5 L13 7 L15 5 L16 6 L14 8 L16 10 L15 11 L13 9 L11 11 L10 10 L12 8 L10 6 Z" : "M11 4 Q17 8 11 12 L10 11 Q14 8 10 5 Z")
					enabled: !!panel.output.audio
					onClicked: panel.output.audio.muted = !panel.output.muted
				}
				C.Slider {
					id: slider
					Layout.fillWidth: true
					Layout.rightMargin: 5
					implicitHeight: 24
					padding: 0
					enabled: !!panel.output.audio
					value: Math.min(1, panel.output.percent / 100)
					Accessible.name: qsTr("Output volume")
					onMoved: panel.output.audio.volume = value
					background: Rectangle {
						anchors.verticalCenter: parent.verticalCenter
						width: slider.width; height: 8; radius: 4; color: "#282d37"
						Rectangle { width: parent.width * slider.visualPosition; height: parent.height; radius: 4; color: "#e5e9f2" }
					}
					handle: Rectangle { x: slider.visualPosition * (slider.width - width); anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; radius: 8; color: "#fafbff" }
				}
			}
		}
		Tile {
			Layout.fillWidth: true
			implicitHeight: 138
			gradient: Gradient {
				orientation: Gradient.Horizontal
				GradientStop { position: 0; color: "#544338" }
				GradientStop { position: 1; color: "#393336" }
			}
			border.color: "#6d5947"
			Label { x: 16; y: 12; text: qsTr("Countdown"); color: "#ffd29b" }
			Row {
				x: 15; y: 32; spacing: 5
				Label { text: panel.minutes; font.pixelSize: 34; font.weight: Font.Medium }
				Text { anchors.baseline: parent.children[0].baseline; text: qsTr("min"); color: "#d8c6b6"; font.pixelSize: 15 }
			}
			Row {
				anchors { right: parent.right; rightMargin: 14; top: parent.top; topMargin: 35 }
				spacing: 4
				IslandButton { autoRepeat: true; text: qsTr("Subtract a minute"); surface: "#665650"; glyph: "M3 7 H13 V9 H3 Z"; enabled: panel.minutes > 1; onClicked: panel.minutes-- }
				IslandButton { autoRepeat: true; text: qsTr("Add a minute"); surface: "#665650"; glyph: "M3 7 H7 V3 H9 V7 H13 V9 H9 V13 H7 V9 H3 Z"; enabled: panel.minutes < 1440; onClicked: panel.minutes++ }
			}
			RowLayout {
				anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 13 }
				spacing: 4
				Repeater {
					model: [5, 15, 25, 60]
					C.AbstractButton {
						id: preset
						required property int modelData
						Layout.preferredWidth: 36; implicitHeight: 28
						text: qsTr("%1 minutes").arg(modelData)
						background: Rectangle { radius: 14; color: panel.minutes === preset.modelData ? "#8c6950" : preset.hovered ? "#695751" : "#514747" }
						contentItem: Label { text: preset.modelData + "m"; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
						onClicked: panel.minutes = modelData
					}
				}
				Item { Layout.fillWidth: true }
				C.AbstractButton {
					id: start
					text: qsTr("Start")
					implicitWidth: 74; implicitHeight: 32
					background: Rectangle { radius: 16; color: start.down ? "#de9854" : start.hovered ? "#ffd099" : "#ffbc72" }
					contentItem: Label { text: start.text; color: "#322013"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
					onClicked: panel.timers.start(panel.minutes)
				}
			}
		}
	}
}
