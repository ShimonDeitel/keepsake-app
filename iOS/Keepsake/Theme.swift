import SwiftUI

/// Keepsake's identity: deep evergreen backdrop with a berry-red accent and
/// a warm gold ribbon highlight, evoking a wrapped gift. Distinct from every
/// sibling app's palette (no cream/soil/teal/plum reuse).
enum KSTheme {
    static let backdrop = Color(red: 0.055, green: 0.114, blue: 0.086)     // deep evergreen
    static let surface = Color(red: 0.086, green: 0.161, blue: 0.125)
    static let surfaceRaised = Color(red: 0.114, green: 0.208, blue: 0.161)
    static let paper = Color(red: 0.965, green: 0.949, blue: 0.918)
    static let ink = Color(red: 0.965, green: 0.949, blue: 0.918)
    static let inkFaded = Color(red: 0.965, green: 0.949, blue: 0.918).opacity(0.6)
    static let rule = Color.white.opacity(0.10)

    static let berry = Color(red: 0.788, green: 0.208, blue: 0.267)
    static let berryBright = Color(red: 0.878, green: 0.294, blue: 0.337)
    static let gold = Color(red: 0.831, green: 0.686, blue: 0.322)
    static let goldBright = Color(red: 0.914, green: 0.784, blue: 0.427)
    static let danger = Color(red: 0.827, green: 0.298, blue: 0.298)

    static let titleFont = Font.system(.title2, design: .rounded).weight(.bold)
    static let headlineFont = Font.system(.headline, design: .rounded).weight(.semibold)
    static let displayFont = Font.system(size: 44, weight: .bold, design: .rounded).monospacedDigit()
}

struct DismissKeyboardOnTap: ViewModifier {
    func body(content: Content) -> some View {
        content.simultaneousGesture(
            TapGesture().onEnded {
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil, from: nil, for: nil
                )
            }
        )
    }
}

extension View {
    func dismissKeyboardOnTap() -> some View {
        modifier(DismissKeyboardOnTap())
    }
}

enum Haptics {
    static var enabled: Bool = true

    static func light() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
