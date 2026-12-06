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
						HStack {
							Label(console.name.isEmpty ? tr("Console", "Консоль") : console.name, systemImage: "gamecontroller")
							Spacer()
							Button(tr("Start", "Запустити")) { playing = console }
								.buttonStyle(.borderedProminent)
						}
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
						Label(tr("Translation key (optional)", "Ключ перекладу (необов'язково)"), systemImage: "key")
					}
				} header: {
					Text(tr("3. Better translation", "3. Якісніший переклад"))
				}

				AboutSection()
			}
			.navigationTitle("PS5 Dub")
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
