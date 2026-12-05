pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

ShellRoot {
	id: shell

	readonly property int previewDuration: 3500
	readonly property var players: Mpris.players.values
	property MprisPlayer selectedPlayer: null

	function selectPlayer(changedPlayer) {
		const playing = MprisPlaybackState.Playing
		const current = players.includes(selectedPlayer) ? selectedPlayer : null
		if (changedPlayer?.playbackState === playing && players.includes(changedPlayer)) {
			selectedPlayer = changedPlayer
		} else if (current?.playbackState !== playing) {
			selectedPlayer = players.find(player => player.playbackState === playing)
				?? current ?? players.find(player => player.playbackState === MprisPlaybackState.Paused) ?? null
		}
	}

	onPlayersChanged: selectPlayer(null)

	MakoNotifications { id: notifications; previewDuration: shell.previewDuration }

	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}

	CalendarEvents {
		id: upcoming
		startDate: clock.date
		dayCount: 90
	}

	Variants {
		model: shell.players
		Connections {
			required property MprisPlayer modelData
			target: modelData
			Component.onCompleted: shell.selectPlayer(modelData)
			function onPlaybackStateChanged() { shell.selectPlayer(modelData) }
		}
	}

	Variants {
		model: Quickshell.screens

		PanelWindow {
			required property ShellScreen modelData

			screen: modelData
			anchors { top: true; left: true; right: true }
			implicitHeight: Math.ceil(island.height) + 10
			exclusiveZone: island.compactHeight + 10
			color: "transparent"
			mask: Region { item: island }

			Island {
				id: island
				anchors.horizontalCenter: parent.horizontalCenter
				anchors.top: parent.top
				anchors.topMargin: 5
				availableWidth: parent.width
				date: clock.date
				upcomingEvents: upcoming
				player: shell.selectedPlayer
				notification: notifications.latest
				previewDuration: shell.previewDuration
			}
		}
	}
}
