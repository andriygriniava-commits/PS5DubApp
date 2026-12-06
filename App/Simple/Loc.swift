import Foundation

/// Interface language follows the phone: Ukrainian on a Ukrainian phone, English otherwise.
func tr(_ en: String, _ uk: String) -> String {
	(Locale.preferredLanguages.first ?? "en").hasPrefix("uk") ? uk : en
}
