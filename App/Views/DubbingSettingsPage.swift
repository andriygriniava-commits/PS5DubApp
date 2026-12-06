import SwiftUI

/// Налаштування озвучки субтитрів: ключ Gemini, рамка, перевірка голосу, живий статус.
struct DubbingSettingsPage: View {

	@ObservedObject private var dub = DubbingController.shared
	@State private var checking = false

	private func percent(_ value: Double) -> String { "\(Int((value * 100).rounded()))%" }

	var body: some View {
		Form {
			Section {
				Toggle("Озвучка субтитрів", isOn: $dub.isEnabled)
				Toggle("Показувати рамку й статус на стрімі", isOn: $dub.showRegion)
			} footer: {
				Text("Рамку видно лише в режимі Display > Fit. Розпізнається тільки текст усередині зеленої рамки.")
			}

			Section {
				SecureField("API-ключ Gemini", text: $dub.apiKey)
					.textInputAutocapitalization(.never)
					.autocorrectionDisabled()
				Button(checking ? "Перевірка..." : "Перевірити ключ") {
					checking = true
					dub.validateKey { checking = false }
				}
				.disabled(checking)
				Text(dub.keyStatus)
					.font(.footnote)
					.foregroundStyle(dub.keyOK ? Color.green : Color.orange)
			} header: {
				Text("Ключ Google Gemini")
			}

			Section {
				VStack(alignment: .leading) {
					Text("Зліва: \(percent(dub.region.x))")
					Slider(value: $dub.region.x, in: 0...1)
				}
				VStack(alignment: .leading) {
					Text("Зверху: \(percent(dub.region.y))")
					Slider(value: $dub.region.y, in: 0...1)
				}
				VStack(alignment: .leading) {
					Text("Ширина: \(percent(dub.region.width))")
					Slider(value: $dub.region.width, in: 0.05...1)
				}
				VStack(alignment: .leading) {
					Text("Висота: \(percent(dub.region.height))")
					Slider(value: $dub.region.height, in: 0.03...1)
				}
			} header: {
				Text("Рамка субтитрів")
			}

			Section {
				Button("Перевірити голос") { dub.testVoice() }
				Text(dub.voiceInfo).font(.footnote).foregroundStyle(.secondary)
			} header: {
				Text("Голос")
			}

			Section {
				LabeledContent("Етап", value: dub.pipelineStatus)
				LabeledContent("Розпізнано", value: dub.lastRecognized)
				LabeledContent("Переклад", value: dub.lastTranslation)
				LabeledContent("Кадрів перевірено", value: "\(dub.framesChecked)")
				LabeledContent("Рядків знайдено", value: "\(dub.textsFound)")
				LabeledContent("Перекладено", value: "\(dub.translated)")
				LabeledContent("Помилок", value: "\(dub.failures)")
				Button("Скинути лічильники") { dub.resetCounters() }
			} header: {
				Text("Статус у реальному часі")
			}
		}
		.navigationTitle("Dubbing")
	}
}

/// Зелена рамка й рядок статусу поверх картинки стріму. Рамка відповідає кадру відео в режимі Fit.
struct DubbingRegionOverlay: View {

	let videoAspect: CGFloat?
	@ObservedObject private var dub = DubbingController.shared

	var body: some View {
		GeometryReader { geo in
			if dub.showRegion, let aspect = videoAspect {
				let size = geo.size
				let videoWidth = (size.width / size.height > aspect) ? size.height * aspect : size.width
				let videoHeight = (size.width / size.height > aspect) ? size.height : size.width / aspect
				let originX = (size.width - videoWidth) / 2
				let originY = (size.height - videoHeight) / 2
				let r = dub.region

				ZStack(alignment: .topLeading) {
					Rectangle()
						.stroke(Color.green, style: StrokeStyle(lineWidth: 2, dash: [6]))
						.background(Color.green.opacity(0.12))
						.frame(width: CGFloat(r.width) * videoWidth, height: CGFloat(r.height) * videoHeight)
						.offset(x: originX + CGFloat(r.x) * videoWidth, y: originY + CGFloat(r.y) * videoHeight)

					VStack(alignment: .leading, spacing: 2) {
						Text(dub.isEnabled ? dub.pipelineStatus : "Озвучка вимкнена")
						if dub.isEnabled {
							Text("Текст: \(dub.lastRecognized)").lineLimit(1)
							Text("Переклад: \(dub.lastTranslation)").lineLimit(1)
						}
					}
					.font(.caption2)
					.foregroundStyle(.white)
					.padding(6)
					.background(Color.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 6))
					.padding(.top, 8)
					.padding(.leading, 8)
				}
				.frame(width: size.width, height: size.height, alignment: .topLeading)
			}
		}
		.allowsHitTesting(false)
	}
}
