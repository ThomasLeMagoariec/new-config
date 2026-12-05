import QtQuick

Text {
	required property date date

	text: Qt.formatTime(date, "hh:mm")
	color: "#fafafa"
	font.family: "Inter"
	font.pixelSize: 17
	font.weight: Font.DemiBold
	font.features: { "tnum": 1 }
}
