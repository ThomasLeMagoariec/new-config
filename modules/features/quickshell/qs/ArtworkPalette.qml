import QtQuick

Canvas {
	required property Image artwork
	readonly property url readySource: artwork.status === Image.Ready ? artwork.source : ""
	property url sampledSource
	readonly property color fallback: "#f4f3f1"
	property color coverColor: fallback

	width: 16
	height: 16
	opacity: 0
	onAvailableChanged: if (available) requestPaint()
	onReadySourceChanged: requestPaint()
	onImageLoaded: requestPaint()

	onPaint: {
		if (sampledSource.toString() !== readySource.toString()) {
			if (sampledSource.toString()) unloadImage(sampledSource)
			sampledSource = readySource
			if (sampledSource.toString()) loadImage(sampledSource, artwork.sourceSize)
		}
		if (!sampledSource.toString() || !isImageLoaded(sampledSource)) {
			coverColor = fallback
			return
		}

		const ctx = getContext("2d")
		ctx.clearRect(0, 0, width, height)
		ctx.drawImage(sampledSource.toString(), 0, 0, width, height)
		const pixels = ctx.getImageData(0, 0, width, height).data
		const bins = []
		let dominant = null
		for (let i = 0; i < pixels.length; i += 4) {
			const alpha = pixels[i + 3]
			if (alpha === 0) continue
			const r = pixels[i]
			const g = pixels[i + 1]
			const b = pixels[i + 2]
			// Group similar shades and average the most common group by visible area.
			const key = (r >> 6) * 16 + (g >> 6) * 4 + (b >> 6)
			if (!bins[key]) bins[key] = { weight: 0, r: 0, g: 0, b: 0 }
			const bin = bins[key]
			bin.weight += alpha
			bin.r += r * alpha
			bin.g += g * alpha
			bin.b += b * alpha
			if (!dominant || bin.weight > dominant.weight) dominant = bin
		}

		coverColor = dominant ? Qt.rgba(dominant.r / (255 * dominant.weight),
			dominant.g / (255 * dominant.weight), dominant.b / (255 * dominant.weight), 1) : fallback
	}
}
