import Foundation

/// A purchased line. It keeps a copy of the product so past orders still display if the catalogue changes.
struct OrderLine: Identifiable, Codable, Equatable, Sendable {
    let product: Product
    let size: String
    let quantity: Int
    let unitPriceCents: Int

    var id: String { "\(product.id)#\(size)" }
    var lineTotalCents: Int { unitPriceCents * quantity }
}

struct Order: Identifiable, Codable, Equatable, Sendable {
    let id: String
    let placedAt: Date
    let lines: [OrderLine]
    let pricing: OrderPricing
    let delivery: DeliveryOption
    let payment: PaymentMethod
    let shipTo: ShippingAddress
    let email: String
    let paymentReference: String

    var itemCount: Int { lines.reduce(0) { $0 + $1.quantity } }

    /// A short, human-friendly order number such as "CC-482913".
    static func makeNumber() -> String {
        "CC-" + String(Int.random(in: 100_000...999_999))
    }
}
