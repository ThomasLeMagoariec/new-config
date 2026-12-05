pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic as Controls

Rectangle {
	id: card

	required property date date
	required property CalendarEvents events

	readonly property var upcoming: {
		const result = []
		const now = Qt.formatTime(date, "HH:mm")
		for (let i = 0; i < events.days.length; i++) {
			const day = new Date(date.getFullYear(), date.getMonth(), date.getDate() + i)
			const key = Qt.formatDate(day, "yyyy-MM-dd")
			const label = i === 0 ? qsTr("Today") : i === 1 ? qsTr("Tomorrow") : day.toLocaleDateString(Qt.locale(), "ddd d MMM")
			for (const event of events.days[i]) {
				const time = event["start-time"]
				// Multi-day events appear in each day's results. List each occurrence at its start.
				if (event["start-date"] !== key || (i === 0 && time && time < now)) continue
				result.push({ title: event.title || qsTr("Untitled event"), when: label + " · " + (time || qsTr("All day")) })
				if (result.length === 5) return result
			}
		}
		return result
	}

	color: "#242426"
	radius: 14

	Text {
		id: heading
		anchors { top: parent.top; left: parent.left; margins: 12 }
		text: qsTr("Upcoming")
		color: "#fafafa"
		font.family: "Inter"
		font.pixelSize: 14
		font.weight: Font.DemiBold
	}

	ListView {
		id: list
		anchors { top: heading.bottom; bottom: parent.bottom; left: parent.left; right: parent.right; margins: 12 }
		model: card.upcoming
		clip: true
		spacing: 8
		Controls.ScrollBar.vertical: Controls.ScrollBar {}

		delegate: Column {
			required property var modelData
			id: entry
			width: list.width - 8

			Text {
				width: parent.width
				text: entry.modelData.title
				textFormat: Text.PlainText
				elide: Text.ElideRight
				color: "#ededf0"
				font.family: "Inter"
				font.pixelSize: 13
				font.weight: Font.Medium
			}

			Text {
				width: parent.width
				text: entry.modelData.when
				elide: Text.ElideRight
				color: "#c6a0f6"
				font.family: "Inter"
				font.pixelSize: 12
			}
		}
	}

	Text {
		anchors.fill: list
		visible: card.upcoming.length === 0
		text: !card.events.connected ? qsTr("Connect iCloud Calendar to see events")
			: card.events.failed ? qsTr("Calendar unavailable")
			: card.events.days.length === 0 ? qsTr("Loading…")
			: qsTr("No events in the next %1 days").arg(card.events.dayCount)
		horizontalAlignment: Text.AlignHCenter
		verticalAlignment: Text.AlignVCenter
		wrapMode: Text.Wrap
		color: "#a7a7ae"
		font.family: "Inter"
		font.pixelSize: 13
	}
}
