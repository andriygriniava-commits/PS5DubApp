import PS5DubKit
import SwiftUI

/// The whole app in one list: account, console, optional translation key, start.
struct MainFlowView: View {
	@Environment(ConsoleStore.self) private var store
	@AppStorage("lastPSNAccountID") private var accountID = ""
	@State private var showingSignIn = false
	@State private var showingAdd = false
	@State private var playing: Console?

	var body: some View {
		NavigationStack {
			List {
				Section {
					Text(tr("Aurevo — Feel every story", "Aurevo — Відчуй кожну історію"))
						.font(.title3.weight(.semibold))
						.foregroundStyle(.secondary)
						.frame(maxWidth: .infinity, alignment: .center)
				}
				.listRowBackground(Color.clear)

				Section {
					if accountID.isEmpty {
						Button { showingSignIn = true } label: {
							Label(tr("Sign in", "Увійти"), systemImage: "person.crop.circle")
						}
					} else {
						HStack {
							Label(tr("Signed in", "Ви увійшли"), systemImage: "checkmark.circle.fill")
								.foregroundStyle(.green)
							Spacer()
							Button(tr("Change", "Змінити")) { showingSignIn = true }.font(.callout)
						}
					}
				} header: {
					Text(tr("1. Account", "1. Обліковий запис"))
				} footer: {
					Text(tr("The account the console plays under. Only your account ID is looked up; your password is not stored.",
					        "Обліковий запис, під яким працює консоль. Зберігається лише ідентифікатор акаунта, пароль не зберігається."))
				}

				Section {
					ForEach(store.consoles) { console in
						VStack(spacing: 10) {
							Label(console.name.isEmpty ? tr("Console", "Консоль") : console.name, systemImage: "gamecontroller")
								.frame(maxWidth: .infinity, alignment: .leading)
							Button {
								playing = console
							} label: {
								Text(tr("Connect to the console", "Під'єднатись до консолі"))
									.font(.headline)
									.frame(maxWidth: .infinity)
									.padding(.vertical, 8)
							}
							.buttonStyle(.borderedProminent)
							.controlSize(.large)
							.disabled(accountID.isEmpty)
							if accountID.isEmpty {
								Text(tr("Sign in first (step 1).", "Спершу увійдіть в обліковий запис (крок 1)."))
									.font(.footnote)
									.foregroundStyle(.secondary)
							}
						}
						.padding(.vertical, 4)
					}
					.onDelete { offsets in
						for index in offsets { store.remove(store.consoles[index]) }
					}
					Button { showingAdd = true } label: {
						Label(store.consoles.isEmpty ? tr("Link a console", "Прив'язати консоль") : tr("Link another console", "Прив'язати ще одну"),
						      systemImage: "plus.circle")
					}
					.disabled(accountID.isEmpty)
				} header: {
					Text(tr("2. Console", "2. Консоль"))
				} footer: {
					Text(accountID.isEmpty
						? tr("Sign in first.", "Спершу увійдіть в обліковий запис.")
						: tr("The console must be on, or in rest mode, and on the same Wi-Fi.",
						     "Консоль має бути увімкнена (або в режимі очікування) і в тій самій мережі Wi-Fi."))
				}

				Section {
					NavigationLink {
						DubbingSettingsPage()
					} label: {
						Label(tr("Language and voice", "Мова та голос"), systemImage: "waveform")
					}
				} header: {
					Text(tr("3. Language and voice", "3. Мова та голос"))
				}

				AboutSection()
			}
			.navigationTitle("AUREVO")
			.sheet(isPresented: $showingSignIn) {
				PSNSignInView { id in
					accountID = id
					showingSignIn = false
				}
			}
			.sheet(isPresented: $showingAdd) { AddConsoleView() }
			.fullScreenCover(item: $playing) { console in
				DubScreen(console: console)
			}
		}
	}
}
