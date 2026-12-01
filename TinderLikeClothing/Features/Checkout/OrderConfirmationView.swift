import SwiftUI

/// Full-screen crimson "thank you" shown after a successful checkout.
struct OrderConfirmationView: View {
    let order: Order

    @Environment(\.dismiss) private var dismiss
    @Environment(AppRouter.self) private var router
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 18) {
            Spacer()

            ZStack {
                Circle()
                    .fill(.white)
                    .frame(width: 116, height: 116)
                Image(systemName: "checkmark")
                    .font(.system(size: 50, weight: .bold))
                    .foregroundStyle(Theme.crimson)
            }
            .scaleEffect(appeared ? 1 : 0.4)
            .opacity(appeared ? 1 : 0)

            Text("Order placed!")
                .font(.system(.largeTitle, design: .serif).weight(.bold))

            Text("Thanks, \(firstName). We're getting your order ready.")
                .font(.body)
                .multilineTextAlignment(.center)
                .opacity(0.92)

            VStack(spacing: 12) {
                ConfirmationRow(title: "Order number", value: order.id)
                ConfirmationRow(title: "Items", value: "\(order.itemCount)")
                ConfirmationRow(title: order.delivery.title, value: order.delivery.estimate)
                ConfirmationRow(title: "Total", value: Money.format(order.pricing.totalCents))
            }
            .padding(18)
            .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .padding(.top, 6)

            Text("Demo order — no payment was taken.")
                .font(.footnote)
                .opacity(0.8)

            Spacer()

            Button("Keep swiping") {
                router.tab = .discover
                dismiss()
            }
            .buttonStyle(WhiteButtonStyle())

            Button("View my orders") {
                router.tab = .orders
                dismiss()
            }
            .font(.headline)
            .padding(.vertical, 8)
        }
        .padding(24)
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.crimsonGradient.ignoresSafeArea())
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.1)) { appeared = true }
        }
        .sensoryFeedback(.success, trigger: appeared) { _, new in new }
    }

    private var firstName: String {
        order.shipTo.fullName.split(separator: " ").first.map(String.init) ?? "there"
    }
}

private struct ConfirmationRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title).opacity(0.85)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
        .font(.subheadline)
    }
}

struct WhiteButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Theme.crimson)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(.white, in: Capsule())
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
