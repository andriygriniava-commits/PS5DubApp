import PS5DubKit
import SwiftUI

/// The picture from the console with the subtitle area on top, and the dubbing controls under it.
/// No game controls: the game is played on the TV.
struct DubScreen: View {
	let console: Console
	@Environment(ConsoleStore.self) private var store
	@Environment(\.dismiss) private var dismiss
	@State private var session: StreamSession?
	@State private var pin = ""

	private static let aspect: CGFloat = 16.0 / 9.0

	var body: some View {
		VStack(spacing: 0) {
			HStack {
				Button(tr("Close", "Закрити")) { close() }
				Spacer()
			}
			.padding(.horizontal)
			.padding(.vertical, 8)

			ZStack {
				Color.black
				if let session, let renderer = session.renderer {
					DubVideoView(renderer: renderer, aspect: Self.aspect)
					DubbingRegionEditor(videoAspect: Self.aspect)
				}
				stateOverlay
			}
			.aspectRatio(Self.aspect, contentMode: .fit)

			ScrollView {
				VStack(alignment: .leading, spacing: 12) {
					DubbingControlPanel()
					DubbingLanguagePackHost()
				}
				.padding()
			}
		}
		.background(Color(.systemBackground))
		.onAppear { open() }
		.onDisappear { close() }
	}

	@ViewBuilder private var stateOverlay: some View {
		if let session {
			switch session.state {
			case .streaming:
				EmptyView()
			case .idle, .connecting:
				message(tr("Connecting to the console...", "З'єднання з консоллю..."), spinner: true)
			case .reconnecting, .applyingSettings:
				message(tr("Reconnecting...", "Повторне з'єднання..."), spinner: true)
			case .needsPIN:
				VStack(spacing: 8) {
					Text(tr("The console asks for a login code", "Консоль просить код входу"))
					TextField("PIN", text: $pin)
						.keyboardType(.numberPad)
						.textFieldStyle(.roundedBorder)
						.frame(width: 140)
					Button(tr("Send", "Надіслати")) { session.submitPIN(pin) }
						.buttonStyle(.borderedProminent)
				}
				.foregroundStyle(.white)
			case .consoleAsleep:
				message(tr("The console went to sleep", "Консоль перейшла в режим сну"), spinner: false)
			case .ended(let error):
				message(error ?? tr("Connection closed", "З'єднання закрито"), spinner: false)
			}
		}
	}

	private func message(_ text: String, spinner: Bool) -> some View {
		VStack(spacing: 8) {
			if spinner { ProgressView().tint(.white) }
			Text(text).multilineTextAlignment(.center).padding(.horizontal)
		}
		.foregroundStyle(.white)
	}

	private func open() {
		guard session == nil else { return }
		var settings = StreamSettings()
		// Fixed values chosen for reading subtitles, not for gaming
		settings.resolution = .p1080
		settings.fps = 30
		settings.bitrateMbps = 15
		settings.autoBitrate = false
		settings.codec = .h265
		settings.hdr = false
		settings.microphone = false
		settings.frameGeneration = false
		settings.highRefreshDisplay = false
		settings.backgroundAudio = false
		let created = StreamSession(console: console, settings: settings)
		let store = store, id = console.id
		created.latestConsole = { store.consoles.first { $0.id == id } }
		session = created
		created.start()
	}

	private func close() {
		DubbingController.shared.stopDubbing()
		session?.stop()
		session = nil
		dismiss()
	}
}

/// Hosts the Metal picture. Touch input is off: it only shows the picture.
private struct DubVideoView: UIViewRepresentable {
	let renderer: MetalRenderer
	let aspect: CGFloat

	func makeUIView(context: Context) -> StreamMetalView {
		let view = StreamMetalView(renderer: renderer)
		view.highRefresh = false
		view.videoAspectForLetterbox = aspect
		return view
	}

	func updateUIView(_ uiView: StreamMetalView, context: Context) {}
}
