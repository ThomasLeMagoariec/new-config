import QtQuick
import Quickshell
import Quickshell.Io

Scope {
	id: feed

	required property date startDate
	required property int dayCount
	readonly property string startKey: Qt.formatDate(startDate, "yyyy-MM-dd")
	readonly property string rangeKey: startKey + "/" + dayCount
	readonly property string home: Quickshell.env("HOME")
	readonly property string dataDir: home + "/.local/share/quickshell-icloud"
	property bool connected: false
	property bool failed: false
	property var days: []

	function refresh() {
		if (!connected) return
		if (query.running) {
			query.pending = true
			return
		}
		query.rangeKey = rangeKey
		query.dayCount = dayCount
		query.command = [dataDir + "/khal/bin/khal", "-c", home + "/.config/quickshell-icloud/khal.conf",
			"list", "--json", "title", "--json", "start-date", "--json", "start-time", "--json", "status",
			startKey, dayCount + "d"]
		query.running = true
	}

	onRangeKeyChanged: {
		days = []
		failed = false
		if (connected) Qt.callLater(refresh)
	}

	FileView {
		path: feed.dataDir + "/last-sync"
		preload: true
		watchChanges: true
		printErrors: false
		onFileChanged: reload()
		onLoaded: {
			feed.connected = true
			feed.refresh()
		}
		onLoadFailed: {
			feed.connected = false
			feed.days = []
		}
	}

	Process {
		id: query
		property string rangeKey
		property int dayCount
		property bool pending: false
		stdout: StdioCollector { id: output }
		onExited: (code) => {
			if (feed.connected && query.rangeKey === feed.rangeKey) {
				try {
					if (code !== 0) throw Error()
					// khal emits one JSON array for each local date, including empty days.
					const dates = output.text.trim().split("\n").map(line =>
						JSON.parse(line).filter(event => event.status !== "CANCELLED"))
					if (dates.length !== query.dayCount) throw Error()
					feed.days = dates
					feed.failed = false
				} catch (error) {
					feed.failed = true
				}
			}
			if (pending) {
				pending = false
				Qt.callLater(feed.refresh)
			}
		}
	}
}
