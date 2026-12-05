pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic as Controls

Rectangle {
	id: card

	required property date date
	property int monthOffset: 0
	readonly property date shownMonth: new Date(date.getFullYear(), date.getMonth() + monthOffset, 1)
	property date selectedDate
	property bool agendaOpen: false
	readonly property var agenda: events.days[selectedDate.getDate() - 1] ?? []

	CalendarEvents {
		id: events
		startDate: card.shownMonth
		dayCount: new Date(startDate.getFullYear(), startDate.getMonth() + 1, 0).getDate()
	}

	function showDay(year, month, day) {
		selectedDate = new Date(year, month, day)
		monthOffset = (year - date.getFullYear()) * 12 + month - date.getMonth()
		agendaOpen = true
	}

	color: "#242426"
	radius: 14

	Item {
		id: heading
		anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
		height: 28

		IslandButton {
			anchors.left: parent.left
			text: card.agendaOpen ? qsTr("Back to month") : qsTr("Previous month")
			glyph: "M10 3 L5 8 L10 13 L11.4 11.6 L7.8 8 L11.4 4.4 Z"
			onClicked: {
				if (card.agendaOpen) card.agendaOpen = false
				else card.monthOffset--
			}
		}

		Text {
			anchors.centerIn: parent
			text: card.agendaOpen ? card.selectedDate.toLocaleDateString(Qt.locale(), "ddd d MMM")
				: card.shownMonth.toLocaleDateString(Qt.locale(), "MMMM yyyy")
			color: "#fafafa"
			font.family: "Inter"
			font.pixelSize: 14
			font.weight: Font.DemiBold
		}

		IslandButton {
			anchors.right: parent.right
			visible: !card.agendaOpen
			text: qsTr("Next month")
			glyph: "M6 3 L11 8 L6 13 L4.6 11.6 L8.2 8 L4.6 4.4 Z"
			onClicked: card.monthOffset++
		}
	}

	Controls.DayOfWeekRow {
		id: weekdays
		visible: !card.agendaOpen
		anchors { top: heading.bottom; left: heading.left; right: heading.right }
		height: 20
		padding: 0
		spacing: 0
		delegate: Text {
			required property string narrowName
			text: narrowName
			horizontalAlignment: Text.AlignHCenter
			verticalAlignment: Text.AlignVCenter
			color: "#a7a7ae"
			font.family: "Inter"
			font.pixelSize: 11
		}
	}

	Controls.MonthGrid {
		id: grid
		visible: !card.agendaOpen
		anchors { top: weekdays.bottom; bottom: parent.bottom; bottomMargin: 8; left: heading.left; right: heading.right }
		year: card.shownMonth.getFullYear()
		month: card.shownMonth.getMonth()
		locale: weekdays.locale
		padding: 0
		spacing: 0

		delegate: Item {
			id: cell
			required property var model
			readonly property bool isToday: model.day === card.date.getDate()
				&& model.month === card.date.getMonth() && model.year === card.date.getFullYear()

			Rectangle {
				anchors.centerIn: parent
				width: Math.min(26, parent.width)
				height: Math.min(20, parent.height)
				radius: height / 2
				color: "#f6f6f8"
				visible: cell.isToday
			}

			Text {
				anchors.centerIn: parent
				text: cell.model.day
				color: cell.isToday ? "#19191c" : cell.model.month === grid.month ? "#ededf0" : "#828289"
				font.family: "Inter"
				font.pixelSize: 12
				font.weight: cell.isToday ? Font.Bold : Font.Normal
			}

			Rectangle {
				anchors.horizontalCenter: parent.horizontalCenter
				anchors.bottom: parent.bottom
				width: 4
				height: 4
				radius: 2
				color: "#c6a0f6"
				visible: cell.model.month === grid.month && (events.days[cell.model.day - 1]?.length ?? 0) > 0
			}

			TapHandler {
				enabled: events.connected
				onTapped: card.showDay(cell.model.year, cell.model.month, cell.model.day)
			}
		}
	}

	ListView {
		id: agendaList
		visible: card.agendaOpen
		anchors { top: heading.bottom; bottom: parent.bottom; left: heading.left; right: heading.right; margins: 4 }
		model: card.agenda
		clip: true
		spacing: 7
		Controls.ScrollBar.vertical: Controls.ScrollBar {}

		delegate: Row {
			id: eventRow
			required property var modelData
			readonly property string startTime: modelData["start-time"]
			readonly property bool ongoing: modelData["start-date"] < Qt.formatDate(card.selectedDate, "yyyy-MM-dd")
			width: agendaList.width - 6
			spacing: 6
			Text {
				width: 52
				text: !eventRow.startTime ? qsTr("All day") : eventRow.ongoing ? qsTr("Ongoing") : eventRow.startTime
				color: "#c6a0f6"
				font.family: "Inter"
				font.pixelSize: 12
			}
			Text {
				width: parent.width - 58
				text: eventRow.modelData.title || qsTr("Untitled event")
				textFormat: Text.PlainText
				wrapMode: Text.Wrap
				color: "#ededf0"
				font.family: "Inter"
				font.pixelSize: 13
			}
		}

		Text {
			anchors.centerIn: parent
			visible: card.agenda.length === 0
			text: events.failed ? qsTr("Calendar unavailable") : events.days.length === 0 ? qsTr("Loading…") : qsTr("No events")
			color: "#a7a7ae"
			font.family: "Inter"
			font.pixelSize: 13
		}
	}
}
