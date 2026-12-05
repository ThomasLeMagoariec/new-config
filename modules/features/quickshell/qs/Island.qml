pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris

Rectangle {
	id: root

	required property real availableWidth
	required property date date
	required property CalendarEvents upcomingEvents
	required property MprisPlayer player
	required property var notification
	required property OutputVolume output
	required property int previewDuration

	readonly property int compactHeight: 38
	readonly property int inset: 9
	readonly property int cardGap: 8
	readonly property bool expanded: hover.hovered
	readonly property MprisPlayer playingPlayer: player?.playbackState === MprisPlaybackState.Playing ? player : null
	readonly property bool showingNotice: !expanded && !output.active && notification !== null
	readonly property bool showingTrack: !expanded && !output.active && !showingNotice && previewTimer.running && playingPlayer !== null
	readonly property bool previewing: output.active || showingNotice || showingTrack
	readonly property bool stacked: availableWidth < 480
	readonly property real openWidth: Math.min(availableWidth,
		(stacked ? calendarWidth : sideCardWidth + calendarWidth + cardGap) + 2 * inset)
	readonly property int calendarWidth: 240
	readonly property int sideCardWidth: 316
	readonly property int calendarHeight: 198
	readonly property int sideCardHeight: stacked ? 172 : calendarHeight
	readonly property int openHeight: 2 * inset + calendarHeight + (stacked ? sideCardHeight + cardGap : 0)

	readonly property real compactWidth: Math.max(header.implicitWidth,
		output.active ? volumePreview.implicitWidth : showingNotice ? notice.implicitWidth : showingTrack ? preview.implicitWidth : 0)
	width: expanded ? openWidth : Math.min(availableWidth, compactWidth)
	height: expanded ? openHeight + (output.active ? compactHeight : 0) : previewing ? preview.implicitHeight : compactHeight
	color: "#0b0b0d"
	border.color: "#38383c"
	radius: 19
	clip: true

	Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
	Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

	HoverHandler { id: hover }

	Timer { id: previewTimer; interval: root.previewDuration }

	function previewPlayback() {
		if (playingPlayer && !expanded && !notification) previewTimer.restart()
		else previewTimer.stop()
	}

	onPlayingPlayerChanged: previewPlayback()
	onNotificationChanged: if (notification) previewTimer.stop()
	onExpandedChanged: if (expanded) previewTimer.stop()

	Connections {
		target: root.playingPlayer
		function onPostTrackChanged() { root.previewPlayback() }
		function onTrackTitleChanged() { root.previewPlayback() }
	}

	Item {
		id: header
		readonly property real sideWidth: Math.max(day.implicitWidth, battery.implicitWidth)
		implicitWidth: time.implicitWidth + 2 * (17 + 14 + sideWidth)
		width: Math.min(root.availableWidth, implicitWidth)
		height: root.compactHeight
		anchors.horizontalCenter: parent.horizontalCenter
		opacity: root.expanded || root.previewing ? 0 : 1
		visible: opacity > 0
		Behavior on opacity { NumberAnimation { duration: 90 } }

		Text {
			id: day
			anchors.left: parent.left
			anchors.leftMargin: 17
			anchors.right: time.left
			anchors.rightMargin: 14
			anchors.verticalCenter: parent.verticalCenter
			text: root.date.toLocaleDateString(Qt.locale(), "ddd d")
			elide: Text.ElideRight
			color: "#c5c5ce"
			font.family: "Inter"
			font.pixelSize: 14
			font.weight: Font.Medium
		}

		ClockWidget {
			id: time
			anchors.centerIn: parent
			anchors.alignWhenCentered: false
			date: root.date
		}

		BatteryWidget {
			id: battery
			anchors.left: time.right
			anchors.leftMargin: 14
			anchors.right: parent.right
			anchors.rightMargin: 17
			anchors.verticalCenter: parent.verticalCenter
		}
	}

	TrackPreview {
		id: preview
		anchors.horizontalCenter: parent.horizontalCenter
		width: root.width
		height: implicitHeight
		player: root.player
		opacity: root.showingTrack ? 1 : 0
		visible: opacity > 0
		Behavior on opacity { NumberAnimation { duration: 100 } }
	}

	NotificationPreview {
		id: notice
		anchors.horizontalCenter: parent.horizontalCenter
		width: root.width
		height: implicitHeight
		notification: root.notification
		opacity: root.showingNotice ? 1 : 0
		visible: opacity > 0
		Behavior on opacity { NumberAnimation { duration: 100 } }
	}

	VolumePreview {
		id: volumePreview
		anchors.horizontalCenter: parent.horizontalCenter
		y: root.expanded ? root.openHeight - root.inset / 2 : 0
		width: Math.min(root.width, implicitWidth)
		height: root.expanded ? root.compactHeight : implicitHeight
		percent: root.output.percent
		muted: root.output.muted
		opacity: root.output.active ? 1 : 0
		visible: opacity > 0
		Behavior on opacity { NumberAnimation { duration: 100 } }
	}

	Loader {
		anchors.horizontalCenter: parent.horizontalCenter
		y: root.inset
		width: Math.max(0, root.openWidth - 2 * root.inset)
		height: root.openHeight - 2 * root.inset
		active: root.expanded || opacity > 0
		enabled: root.expanded
		opacity: root.expanded ? 1 : 0
		Behavior on opacity { NumberAnimation { duration: 150 } }

		sourceComponent: GridLayout {
			columns: root.stacked ? 1 : 2
			rowSpacing: root.cardGap
			columnSpacing: root.cardGap

			ColumnLayout {
				Layout.fillWidth: true
				Layout.preferredWidth: root.sideCardWidth
				Layout.preferredHeight: root.sideCardHeight
				spacing: 4

				MediaCard {
					visible: root.playingPlayer !== null
					player: root.playingPlayer
					Layout.fillWidth: true
					Layout.fillHeight: true
				}

				UpcomingCard {
					visible: root.playingPlayer === null
					events: root.upcomingEvents
					date: root.date
					Layout.fillWidth: true
					Layout.fillHeight: true
				}

				RowLayout {
					visible: root.player?.playbackState === MprisPlaybackState.Paused
					Layout.fillWidth: true
					spacing: 0

					TrackPreview {
						player: root.player
						Layout.fillWidth: true
						Layout.minimumWidth: 0
						Layout.preferredHeight: 38
					}

					IslandButton {
						text: qsTr("Resume playback")
						glyph: "M4 2 L14 8 L4 14 Z"
						surface: "#303033"
						enabled: root.player?.canPlay ?? false
						onClicked: root.player?.play()
					}
				}
			}

			CalendarCard {
				date: root.date
				Layout.fillWidth: true
				Layout.preferredWidth: root.calendarWidth
				Layout.preferredHeight: root.calendarHeight
			}
		}
	}
}
