import AppKit
import SwiftUI

enum CountTheme {
    // Google neutral palette: #202124, #5F6368, #FFFFFF, #F8F9FA, #DADCE0.
    static let ink = Color(red: 0.125, green: 0.129, blue: 0.141)
    static let paper = Color.white
    static let canvas = Color(red: 0.973, green: 0.976, blue: 0.980)

    static func background(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.125, green: 0.129, blue: 0.141) : paper
    }

    static func foreground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.910, green: 0.918, blue: 0.929) : ink
    }

    static func muted(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.604, green: 0.627, blue: 0.651) : Color(red: 0.373, green: 0.388, blue: 0.408)
    }

    static func line(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.12) : Color(red: 0.855, green: 0.863, blue: 0.878)
    }

    static func card(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.04) : canvas
    }

    static func display(size: CGFloat) -> Font {
        .system(size: size, weight: .regular)
    }

    static func text(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }

    static func label() -> Font {
        .system(size: 11, weight: .medium)
    }
}

struct CountButtonStyle: ButtonStyle {
    var prominent = false
    var compact = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: compact ? 12 : 13, weight: .medium))
            .padding(.horizontal, compact ? 8 : 14)
            .padding(.vertical, compact ? 3 : 6)
            .foregroundStyle(prominent ? CountTheme.background(scheme) : CountTheme.foreground(scheme))
            .background(prominent ? CountTheme.foreground(scheme) : Color.clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                if !prominent {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(CountTheme.line(scheme), lineWidth: 1)
                }
            }
            .opacity(isEnabled ? (configuration.isPressed ? 0.72 : 1) : 0.38)
    }
}

struct SectionLabel: View {
    var title: String
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Text(title)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(CountTheme.muted(scheme))
    }
}
