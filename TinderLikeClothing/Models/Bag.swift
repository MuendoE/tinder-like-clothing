import Foundation

struct BagItem: Identifiable, Codable, Equatable, Sendable {
    let productID: String
    let size: String
    var quantity: Int

    var id: String { "\(productID)#\(size)" }
}

/// The shopping bag. The same product in the same size is one line with a quantity.
struct Bag: Codable, Equatable, Sendable {
    static let maxQuantityPerItem = 10

    private(set) var items: [BagItem] = []

    var isEmpty: Bool { items.isEmpty }

    var totalQuantity: Int { items.reduce(0) { $0 + $1.quantity } }

    mutating func add(productID: String, size: String, quantity: Int = 1) {
        guard quantity > 0 else { return }
        if let index = items.firstIndex(where: { $0.productID == productID && $0.size == size }) {
            items[index].quantity = min(items[index].quantity + quantity, Self.maxQuantityPerItem)
        } else {
            items.append(BagItem(productID: productID, size: size, quantity: min(quantity, Self.maxQuantityPerItem)))
        }
    }

    /// Takes `quantity` off a line, removing the line when it reaches zero.
    mutating func remove(productID: String, size: String, quantity: Int = 1) {
        guard let index = items.firstIndex(where: { $0.productID == productID && $0.size == size }) else { return }
        items[index].quantity -= quantity
        if items[index].quantity <= 0 { items.remove(at: index) }
    }

    mutating func setQuantity(_ quantity: Int, forItemID id: String) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        if quantity <= 0 {
            items.remove(at: index)
        } else {
            items[index].quantity = min(quantity, Self.maxQuantityPerItem)
        }
    }

    mutating func removeItem(id: String) {
        items.removeAll { $0.id == id }
    }

    mutating func removeAll() {
        items.removeAll()
    }

    /// Lines whose product is no longer in the catalogue are ignored.
    func subtotalCents(catalog: [String: Product]) -> Int {
        items.reduce(0) { total, item in
            total + (catalog[item.productID]?.priceCents ?? 0) * item.quantity
        }
    }
}
