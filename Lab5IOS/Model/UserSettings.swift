import SwiftUI
import Combine

enum AppColor: String, CaseIterable, Identifiable, Equatable, Hashable {
    case black, white, yellow, blue, green
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .black: return "Чорний"
        case .white: return "Білий"
        case .yellow: return "Жовтий"
        case .blue: return "Синій"
        case .green: return "Зелений"
        }
    }
    
    var color: Color {
        switch self {
        case .black: return .black
        case .white: return .white
        case .yellow: return .yellow
        case .blue: return .blue
        case .green: return .green
        }
    }
}

enum AppFontStyle: String, CaseIterable, Identifiable, Equatable, Hashable {
    case regular, bold
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .regular: return "Звичайний"
        case .bold:    return "Жирний"
        }
    }
    
    func font(size: CGFloat) -> Font {
        switch self {
        case .regular:
            return .system(size: size)
        case .bold:
            return .system(size: size, weight: .bold)
        }
    }
}

class UserSettings: ObservableObject {
    
    private enum Keys {
        static let textColor = "textColor"
        static let backgroundColor = "backgroundColor"
        static let fontSize = "fontSize"
        static let fontStyle = "fontStyle"
    }
    
    @Published var textColor: AppColor {
        didSet { UserDefaults.standard.set(textColor.rawValue, forKey: Keys.textColor) }
    }
    
    @Published var backgroundColor: AppColor {
        didSet { UserDefaults.standard.set(backgroundColor.rawValue, forKey: Keys.backgroundColor) }
    }
    
    @Published var fontSize: Double {
        didSet { UserDefaults.standard.set(fontSize, forKey: Keys.fontSize) }
    }
    
    @Published var fontStyle: AppFontStyle {
        didSet { UserDefaults.standard.set(fontStyle.rawValue, forKey: Keys.fontStyle) }
    }
    
    init() {
        let defaults = UserDefaults.standard
        
        if let raw = defaults.string(forKey: Keys.textColor),
           let value = AppColor(rawValue: raw) {
            textColor = value
        } else { textColor = .white }
        
        if let raw = defaults.string(forKey: Keys.backgroundColor),
           let value = AppColor(rawValue: raw) {
            backgroundColor = value
        } else { backgroundColor = .black }
        
        let size = defaults.double(forKey: Keys.fontSize)
        fontSize = size == 0 ? 16 : size
        
        if let raw = defaults.string(forKey: Keys.fontStyle),
           let value = AppFontStyle(rawValue: raw) {
            fontStyle = value
        } else { fontStyle = .regular }
    }
}
