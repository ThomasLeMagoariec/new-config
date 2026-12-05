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
	OutputVolume { id: outputVolume }
	CountdownTimers { id: timerService }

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
			id: bar
			required property ShellScreen modelData

			screen: modelData
			anchors { top: true; left: true; right: true }
			implicitHeight: Math.ceil(Math.max(island.height + 10, timerStack.y + timerStack.height))
			exclusiveZone: island.compactHeight + 10
			color: "transparent"
			mask: Region {
				item: island
				Region { item: centerButton }
				Region { item: timerStack }
			}

			TimerStack {
				id: timerStack
				x: 8; y: 6
				timers: timerService
			}

			IslandButton {
				id: centerButton
				anchors.right: parent.right
				anchors.rightMargin: 8
				y: 5
				width: 42; height: 36
				text: qsTr("Control Center")
				surface: center.visible ? "#495385" : "#202025"
				onClicked: center.visible = !center.visible
				glyph: "M2 3 H14 V6 H2 Z M2 10 H14 V13 H2 Z M5 1 H8 V8 H5 Z M10 8 H13 V15 H10 Z"
			}

			PopupWindow {
				id: center
				anchor.item: centerButton
				anchor.edges: Edges.Bottom | Edges.Right
				anchor.gravity: Edges.Bottom | Edges.Left
				anchor.margins.bottom: 5
				grabFocus: true
				color: "transparent"
				implicitWidth: Math.min(350, bar.width - 16)
				implicitHeight: controls.implicitHeight

				ControlCenter {
					id: controls
					anchors.fill: parent
					output: outputVolume
					player: shell.selectedPlayer
					timers: timerService
				}
			}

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
				output: outputVolume
				previewDuration: shell.previewDuration
			}
		}
	}
}
