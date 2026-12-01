import SwiftUI

/// Circular swipe-control button (adapted from the original project's GradientOutlineButton).
struct RoundActionButton: View {
    enum Style {
        /// White circle, coloured icon.
        case outline(Color)
        /// Crimson gradient circle, white icon.
        case filled
    }

    let systemImage: String
    let accessibilityLabel: String
    var diameter: CGFloat = 64
    var style: Style = .outline(Theme.crimson)
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: diameter * 0.38, weight: .bold))
                .foregroundStyle(iconColor)
                .frame(width: diameter, height: diameter)
                .background(background, in: Circle())
                .overlay(Circle().stroke(Theme.hairline, lineWidth: isFilled ? 0 : 1))
                .shadow(color: .black.opacity(isEnabled ? 0.12 : 0.04), radius: 10, y: 4)
                .opacity(isEnabled ? 1 : 0.45)
        }
        .buttonStyle(PressScaleButtonStyle())
        .accessibilityLabel(accessibilityLabel)
    }

    private var isFilled: Bool {
        if case .filled = style { return true }
        return false
    }

    private var iconColor: Color {
        switch style {
        case .outline(let color): color
        case .filled: .white
        }
    }

    private var background: AnyShapeStyle {
        switch style {
        case .outline: AnyShapeStyle(Color.white)
        case .filled: AnyShapeStyle(Theme.crimsonGradient)
        }
    }
}

struct PressScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

#Preview {
    HStack(spacing: 16) {
        RoundActionButton(systemImage: "arrow.uturn.backward", accessibilityLabel: "Undo", diameter: 48, style: .outline(Theme.muted)) {}
        RoundActionButton(systemImage: "xmark", accessibilityLabel: "Pass", style: .outline(Theme.ink)) {}
        RoundActionButton(systemImage: "bag.fill", accessibilityLabel: "Add to bag", diameter: 48) {}
        RoundActionButton(systemImage: "heart.fill", accessibilityLabel: "Want", style: .filled) {}
    }
    .padding()
}
