import Foundation

enum AppLanguage: String, CaseIterable {
    case system
    case english = "en"
    case simplifiedChinese = "zh-Hans"
    case traditionalChinese = "zh-Hant"
    case german = "de"
    case japanese = "ja"
    case french = "fr"
    case spanish = "es"

    var titleKey: String {
        switch self {
        case .system: return "language.system"
        case .english: return "language.english"
        case .simplifiedChinese: return "language.simplifiedChinese"
        case .traditionalChinese: return "language.traditionalChinese"
        case .german: return "language.german"
        case .japanese: return "language.japanese"
        case .french: return "language.french"
        case .spanish: return "language.spanish"
        }
    }

    var resourceCode: String? {
        self == .system ? nil : rawValue
    }
}

final class LocalizationManager {
    static let shared = LocalizationManager()

    private let preferenceKey = "VideoWallpaperLanguage"
    private(set) var language: AppLanguage
    private var languageBundle: Bundle?

    private init() {
        let rawValue = UserDefaults.standard.string(forKey: preferenceKey) ?? ""
        language = AppLanguage(rawValue: rawValue) ?? .system
        languageBundle = Self.bundle(for: language)
    }

    func setLanguage(_ language: AppLanguage) {
        self.language = language
        languageBundle = Self.bundle(for: language)
        UserDefaults.standard.set(language.rawValue, forKey: preferenceKey)
    }

    func text(_ key: String, arguments: [CVarArg] = []) -> String {
        let bundle = languageBundle ?? .main
        let format = bundle.localizedString(forKey: key, value: key, table: nil)
        guard !arguments.isEmpty else { return format }
        let locale = language.resourceCode.map { Locale(identifier: $0) } ?? .current
        return String(format: format, locale: locale, arguments: arguments)
    }

    private static func bundle(for language: AppLanguage) -> Bundle? {
        guard let code = language.resourceCode,
              let path = Bundle.main.path(forResource: code, ofType: "lproj") else {
            return nil
        }
        return Bundle(path: path)
    }
}

func L(_ key: String, _ arguments: CVarArg...) -> String {
    LocalizationManager.shared.text(key, arguments: arguments)
}
