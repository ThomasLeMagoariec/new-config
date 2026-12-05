import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Scope {
	id: output

	readonly property PwNode sink: Pipewire.defaultAudioSink
	readonly property PwNodeAudio audio: sink?.ready ? sink.audio : null
	readonly property bool active: expiry.running
	property int percent: 0
	property bool muted: false
	property bool hasSample: false

	PwObjectTracker { objects: output.sink ? [output.sink] : [] }
	Timer { id: expiry; interval: 1800 }

	function sample() {
		if (!audio || audio.volumes.length === 0) return
		const level = Math.round(audio.volume * 100)
		if (hasSample && (level !== percent || audio.muted !== muted)) expiry.restart()
		percent = level
		muted = audio.muted
		hasSample = true
	}

	onAudioChanged: {
		// The first reading on a new output establishes its starting level.
		hasSample = false
		expiry.stop()
		Qt.callLater(sample)
	}

	Connections {
		target: output.audio
		function onVolumesChanged() { Qt.callLater(output.sample) }
		function onMutedChanged() { Qt.callLater(output.sample) }
	}
}
