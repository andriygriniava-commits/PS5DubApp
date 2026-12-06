import SwiftUI

struct AddConsoleView: View {
	@Environment(ConsoleStore.self) private var store
	@Environment(\.dismiss) private var dismiss

	@AppStorage("lastPSNAccountID") private var accountID = ""
	@State private var discovery = LANDiscovery()
	@State private var selectedID: String?
	@State private var manualEntry = false
	@State private var manualHost = ""
	@State private var manualPS5 = true
	@State private var editingAccountID = false
	@State private var showingSignIn = false
	@State private var pin = ""
	@State private var registering = false
	@State private var error: String?

	var body: some View {
		NavigationStack {
			Form {
				consoleSection
				accountSection

				Section {
					TextField(tr("8-digit code", "8-значний код"), text: $pin)
						.keyboardType(.numberPad)
						.font(.body.monospaced())
				} header: {
					Text(tr("Link code", "Код прив'язки"))
				} footer: {
					Text(tr("On the console open: Settings › System › Remote Play › Link Device, and enter the 8-digit code shown there.", "На консолі відкрийте: Settings › System › Remote Play › Link Device (назви залежать від мови консолі) і введіть тут 8-значний код, який вона покаже."))
				}

				if let error {
					Section { Text(error).foregroundStyle(.red) }
				}
			}
			.navigationTitle(tr("Link a console", "Прив'язка консолі"))
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) { Button(tr("Cancel", "Скасувати")) { dismiss() } }
				ToolbarItem(placement: .confirmationAction) {
					if registering {
						ProgressView()
					} else {
						Button(tr("Link", "Прив'язати")) { Task { await register() } }
							.disabled(!canSubmit)
					}
				}
			}
			.sheet(isPresented: $showingSignIn) {
				PSNSignInView { id in
					accountID = id
					editingAccountID = false
				}
			}
		}
		.onAppear { discovery.start() }
		.onDisappear { discovery.stop() }
		.onChange(of: discovery.consoles) { _, consoles in
			// Pick the only console automatically
			if selectedID == nil, !manualEntry, consoles.count == 1 { selectedID = consoles[0].id }
		}
	}

	// MARK: Console

	@ViewBuilder private var consoleSection: some View {
		Section {
			if !manualEntry {
				if discovery.consoles.isEmpty {
					HStack(spacing: 10) {
						ProgressView()
						Text(tr("Looking for consoles…", "Шукаю консолі…")).foregroundStyle(.secondary)
					}
				}
				ForEach(discovery.consoles) { console in
					Button {
						selectedID = console.id
					} label: {
						HStack {
							VStack(alignment: .leading, spacing: 2) {
								Text(console.name.isEmpty ? tr("Console", "Консоль") : console.name).foregroundStyle(.primary)
								Text("\(console.host) · \(stateText(console))").font(.caption).foregroundStyle(.secondary)
							}
							Spacer()
							if selectedID == console.id {
								Image(systemName: "checkmark").foregroundStyle(.tint)
							}
						}
					}
				}
			} else {
				TextField(tr("IP address, e.g. 192.168.1.50", "IP-адреса, наприклад 192.168.1.50"), text: $manualHost)
					.keyboardType(.numbersAndPunctuation)
					.textInputAutocapitalization(.never)
					.autocorrectionDisabled()
			}
			Button(manualEntry ? tr("Search the network instead", "Шукати в мережі") : tr("Enter IP address manually", "Ввести IP-адресу вручну")) {
				manualEntry.toggle()
			}
			.font(.callout)
		} header: {
			Text(tr("Console", "Консоль"))
		} footer: {
			Text(manualEntry
				? tr("Find it on the console under Settings › System › System Software › Console Information.", "Знайдіть її на консолі: Settings › System › System Software › Console Information.")
				: tr("The console must be on, or in rest mode with Remote Play enabled, and on the same Wi-Fi.", "Консоль має бути увімкнена або в режимі очікування з увімкненою віддаленою грою, і в тій самій мережі Wi-Fi."))
		}
	}

	private func stateText(_ console: DiscoveredConsole) -> String {
		switch console.state {
		case .ready: tr("On", "Увімкнена")
		case .standby: tr("Rest mode", "Режим очікування")
		case .unknown: tr("Unknown", "Невідомо")
		}
	}

	private var selectedConsole: DiscoveredConsole? {
		discovery.consoles.first { $0.id == selectedID }
	}

	private var target: (host: String, ps5: Bool)? {
		if manualEntry {
			let host = manualHost.trimmingCharacters(in: .whitespaces)
			return host.isEmpty ? nil : (host, manualPS5)
		}
		return selectedConsole.map { ($0.host, $0.ps5) }
	}

	// MARK: Account

	@ViewBuilder private var accountSection: some View {
		Section {
			if accountID.isEmpty || editingAccountID {
				Button {
					showingSignIn = true
				} label: {
					Label(tr("Sign in", "Увійти"), systemImage: "person.crop.circle")
				}
				TextField(tr("Or paste the account ID", "Або вставте ідентифікатор акаунта"), text: $accountID)
					.textInputAutocapitalization(.never)
					.autocorrectionDisabled()
					.font(.body.monospaced())
			} else {
				HStack {
					Text(accountID).font(.body.monospaced())
					Spacer()
					Button(tr("Change", "Змінити")) { editingAccountID = true }.font(.callout)
				}
			}
		} header: {
			Text(tr("Account", "Обліковий запис"))
		} footer: {
			Text(tr("Signing in only looks up your account ID, which the console needs to link. Your password and login aren't stored.", "Вхід лише дізнається ідентифікатор акаунта, потрібний консолі для прив'язки. Ваші пароль і логін не зберігаються."))
		}
	}

	// MARK: Register

	private var canSubmit: Bool {
		target != nil && !accountID.isEmpty && pin.count == 8 && UInt32(pin) != nil
	}

	@MainActor
	private func register() async {
		guard let pinValue = UInt32(pin), let target else { return }
		registering = true
		error = nil
		do {
			let registered = try await Registrar.register(host: target.host, ps5: target.ps5, psnAccountIDBase64: accountID, pin: pinValue)
			store.add(registered.console(host: target.host))
			dismiss()
		} catch {
			self.error = error.localizedDescription
		}
		registering = false
	}
}
