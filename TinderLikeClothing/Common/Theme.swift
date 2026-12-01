import SwiftUI

/// Crimson & white brand palette.
enum Theme {
    static let crimson = Color(hex: "DC143C")
    static let crimsonDark = Color(hex: "A50F2D")
    static let crimsonTint = Color(hex: "FCE8EC")
    static let background = Color.white
    static let surface = Color(hex: "F7F7F8")
    static let ink = Color(hex: "1C1C1E")
    static let muted = Color(hex: "6E6E73")
    static let hairline = Color(hex: "E5E5EA")

    static let crimsonGradient = LinearGradient(
        colors: [Color(hex: "EC2A52"), crimsonDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Color {
    /// Creates a colour from a hex string such as "DC143C" or "#DC143C".
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

// MARK: - Buttons

/// Solid crimson capsule, white label. The main call to action on every screen.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PrimaryButton(configuration: configuration)
    }

    private struct PrimaryButton: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(isEnabled ? AnyShapeStyle(Theme.crimsonGradient) : AnyShapeStyle(Color(hex: "C7C7CC")), in: Capsule())
                .scaleEffect(configuration.isPressed ? 0.97 : 1)
                .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
        }
    }
}

/// White capsule with a crimson outline.
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Theme.crimson)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.white, in: Capsule())
            .overlay(Capsule().stroke(Theme.crimson, lineWidth: 1.5))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Shared views

/// Store wordmark for navigation bars.
struct BrandTitle: View {
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "hanger")
                .font(.system(size: 17, weight: .bold))
            Text(StoreConfig.storeName)
                .font(.system(.title3, design: .serif).weight(.bold))
        }
        .foregroundStyle(Theme.crimson)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

struct EmptyStateView<Actions: View>: View {
    let systemImage: String
    let title: String
    let message: String
    @ViewBuilder var actions: () -> Actions

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().fill(Theme.crimsonTint).frame(width: 96, height: 96)
                Image(systemName: systemImage)
                    .font(.system(size: 38, weight: .semibold))
                    .foregroundStyle(Theme.crimson)
            }
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.ink)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
            VStack(spacing: 10) { actions() }
                .padding(.top, 6)
        }
        .padding(32)
        .frame(maxWidth: 360)
    }
}

/// A small "Demo mode" label so nobody mistakes the checkout for a live one.
struct DemoBadge: View {
    var body: some View {
        Label("Demo mode", systemImage: "info.circle.fill")
            .font(.caption.weight(.semibold))
            .foregroundStyle(Theme.crimson)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Theme.crimsonTint, in: Capsule())
    }
}
