import Foundation

enum L10n {
  static let korean: Bool = {
    let code = Locale.preferredLanguages.first ?? "en"
    return code.lowercased().hasPrefix("ko")
  }()

  static var appName: String { t("잔향", "Janhyang") }

  static func t(_ ko: String, _ en: String) -> String { korean ? ko : en }
}
