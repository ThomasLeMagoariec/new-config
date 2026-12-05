import QtQuick
import Quickshell

Scope {
	id: timers
	readonly property ListModel entries: ListModel {}
	property double now: Date.now()

	function start(minutes) {
		if (!Number.isInteger(minutes) || minutes < 1 || minutes > 1440) return
		now = Date.now()
		entries.append({ minutes: minutes, deadline: now + minutes * 60000 })
	}
	function remaining(deadline) {
		const seconds = Math.max(0, Math.ceil((deadline - now) / 1000))
		return seconds === 0 ? qsTr("Time’s up") : Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0")
	}
	Timer {
		interval: 250
		repeat: true
		running: timers.entries.count > 0
		onTriggered: timers.now = Date.now()
	}
}
