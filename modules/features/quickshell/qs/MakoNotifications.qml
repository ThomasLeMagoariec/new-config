import QtQuick
import Quickshell
import Quickshell.Io

Scope {
	id: feed

	required property int previewDuration
	property var latest: null
	// A null snapshot marks startup. Existing notifications should stay in Mako.
	property var previous: null
	property bool refreshPending: false
	readonly property string service: "org.freedesktop.Notifications"
	readonly property string path: "/fr/emersion/Mako"
	readonly property string iface: "fr.emersion.Mako"

	function refresh() {
		if (snapshot.running) refreshPending = true
		else snapshot.running = true
	}

	function clearPreview() {
		expiry.stop()
		latest = null
	}

	function update(properties) {
		const entries = properties.Notifications?.data
		const modes = properties.Modes?.data
		if (!Array.isArray(entries) || !Array.isArray(modes)) return

		const current = {}
		let newest = null
		for (const entry of entries) {
			const id = entry.id.data
			const app = entry["app-name"]?.data || ""
			const summary = entry.summary?.data || ""
			const body = entry.body?.data || ""
			current[id] = JSON.stringify([app, summary, body])
			if (previous && previous[id] !== current[id] && (!newest || id > newest.id)) {
				const title = summary && summary !== app ? summary : body || summary || qsTr("Notification")
				newest = { id, app, title }
			}
		}
		previous = current

		if (modes.includes("do-not-disturb")) {
			clearPreview()
		} else if (newest) {
			latest = newest
			expiry.restart()
		} else if (latest && !(latest.id in current)) {
			clearPreview()
		}
	}

	Timer { id: expiry; interval: feed.previewDuration; onTriggered: feed.latest = null }

	Process {
		id: snapshot
		command: ["busctl", "--user", "--auto-start=no", "--json=short", "call",
			feed.service, feed.path, "org.freedesktop.DBus.Properties", "GetAll", "s", feed.iface]
		stdout: StdioCollector { id: output }
		onExited: (code) => {
			if (code === 0) {
				feed.update(JSON.parse(output.text).data[0])
			} else {
				feed.previous = null
				feed.clearPreview()
			}
			if (feed.refreshPending) {
				feed.refreshPending = false
				Qt.callLater(feed.refresh)
			}
		}
	}

	Process {
		id: monitor
		command: ["busctl", "--user", "--json=short",
			"--match=type='signal',sender='" + feed.service + "',path='" + feed.path
				+ "',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged',arg0='" + feed.iface + "'",
			"--match=type='signal',sender='org.freedesktop.DBus',interface='org.freedesktop.DBus',member='NameOwnerChanged',arg0='" + feed.service + "'",
			"monitor"]
		stdout: SplitParser {
			onRead: line => {
				// busctl monitor emits JSON text sequences with a record separator.
				const json = line.replace(/^\x1e/, "").trim()
				if (!json.startsWith("{")) return
				const event = JSON.parse(json)
				if (event.member === "NameOwnerChanged") {
					feed.previous = {}
					feed.clearPreview()
				}
				feed.refresh()
			}
		}
		onStarted: feed.refresh()
		onExited: {
			feed.previous = null
			feed.clearPreview()
			reconnect.restart()
		}
	}

	Timer { id: reconnect; interval: 5000; onTriggered: monitor.running = true }
	Component.onCompleted: monitor.running = true
}
