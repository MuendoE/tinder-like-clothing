import Foundation

struct PaymentReceipt: Codable, Equatable, Sendable {
    let reference: String
    let amountCents: Int
}

enum PaymentError: LocalizedError, Equatable {
    case declined
    case invalidAmount

    var errorDescription: String? {
        switch self {
        case .declined: "Your payment was declined. Please try another method."
        case .invalidAmount: "There's nothing to pay for yet."
        }
    }
}

/// Takes payment for an order. Real card payments need a payment provider (e.g. Stripe or
/// Apple Pay through Stripe/Adyen) and a small server that creates the payment, so card details
/// never touch this app or your database.
protocol PaymentService: Sendable {
    func charge(amountCents: Int, currencyCode: String, method: PaymentMethod) async throws -> PaymentReceipt
}

/// Demo mode: waits a moment and approves every payment. No money moves.
struct DemoPaymentService: PaymentService {
    var delay: Duration = .seconds(1.2)

    func charge(amountCents: Int, currencyCode: String, method: PaymentMethod) async throws -> PaymentReceipt {
        guard amountCents > 0 else { throw PaymentError.invalidAmount }
        try await Task.sleep(for: delay)
        let prefix = method == .payOnDelivery ? "COD" : "DEMO"
        return PaymentReceipt(reference: "\(prefix)-\(UUID().uuidString.prefix(8))", amountCents: amountCents)
    }
}
