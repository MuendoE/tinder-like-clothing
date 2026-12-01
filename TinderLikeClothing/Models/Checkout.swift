import Foundation

enum DeliveryOption: String, Codable, CaseIterable, Identifiable, Sendable {
    case standard, express

    var id: String { rawValue }

    var title: String {
        switch self {
        case .standard: "Standard delivery"
        case .express: "Express delivery"
        }
    }

    var estimate: String {
        switch self {
        case .standard: "3–5 working days"
        case .express: "Next working day"
        }
    }

    func costCents(forSubtotal subtotalCents: Int) -> Int {
        switch self {
        case .standard:
            subtotalCents >= StoreConfig.freeDeliveryThresholdCents ? 0 : StoreConfig.standardDeliveryCents
        case .express:
            StoreConfig.expressDeliveryCents
        }
    }
}

enum PaymentMethod: String, Codable, CaseIterable, Identifiable, Sendable {
    case card, payOnDelivery

    var id: String { rawValue }

    var title: String {
        switch self {
        case .card: "Credit or debit card"
        case .payOnDelivery: "Pay on delivery"
        }
    }

    var symbolName: String {
        switch self {
        case .card: "creditcard.fill"
        case .payOnDelivery: "shippingbox.fill"
        }
    }
}

struct OrderPricing: Codable, Equatable, Sendable {
    let subtotalCents: Int
    let deliveryCents: Int

    var totalCents: Int { subtotalCents + deliveryCents }

    init(subtotalCents: Int, delivery: DeliveryOption) {
        self.subtotalCents = subtotalCents
        self.deliveryCents = delivery.costCents(forSubtotal: subtotalCents)
    }
}

struct ShippingAddress: Codable, Equatable, Sendable {
    var fullName: String
    var addressLine: String
    var city: String
    var postcode: String
    var country: String

    var formatted: String {
        [fullName, addressLine, "\(city) \(postcode)".trimmingCharacters(in: .whitespaces), country]
            .filter { !$0.isBlank }
            .joined(separator: "\n")
    }
}

/// Everything the shopper types at checkout. Saved on the device so the next checkout is prefilled.
struct CheckoutForm: Codable, Equatable, Sendable {
    var fullName = ""
    var email = ""
    var phone = ""
    var addressLine = ""
    var city = ""
    var postcode = ""
    var country = ""
    var delivery: DeliveryOption = .standard
    var payment: PaymentMethod = .card

    var missingFields: [String] {
        var missing: [String] = []
        if fullName.isBlank { missing.append("Full name") }
        if email.isBlank { missing.append("Email") }
        if addressLine.isBlank { missing.append("Address") }
        if city.isBlank { missing.append("City") }
        if postcode.isBlank { missing.append("Postcode") }
        if country.isBlank { missing.append("Country") }
        return missing
    }

    /// A light sanity check; the real check is the confirmation email from your backend.
    var isEmailValid: Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty, !trimmed.contains(" ") else { return false }
        let domain = parts[1]
        return domain.contains(".") && !domain.hasPrefix(".") && !domain.hasSuffix(".")
    }

    var isValid: Bool { missingFields.isEmpty && isEmailValid }

    var shippingAddress: ShippingAddress {
        ShippingAddress(
            fullName: fullName.trimmingCharacters(in: .whitespacesAndNewlines),
            addressLine: addressLine.trimmingCharacters(in: .whitespacesAndNewlines),
            city: city.trimmingCharacters(in: .whitespacesAndNewlines),
            postcode: postcode.trimmingCharacters(in: .whitespacesAndNewlines),
            country: country.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}

extension String {
    var isBlank: Bool { trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
}
