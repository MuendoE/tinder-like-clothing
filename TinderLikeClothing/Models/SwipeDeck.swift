import Foundation

/// What the shopper did with a card.
enum SwipeDecision: String, Codable, Sendable {
    /// Swiped left: not interested.
    case pass
    /// Swiped right: saved to the wishlist.
    case want
    /// Tapped the bag button: added straight to the bag in a chosen size.
    case bag
}

struct SwipeRecord: Codable, Equatable, Sendable {
    let productID: String
    let decision: SwipeDecision
    /// The size added to the bag, for `.bag` decisions.
    var bagSize: String? = nil
    /// Whether this swipe added the product to the wishlist (so undo only removes what it added).
    var addedToWishlist = false
}

/// Tracks which products the shopper has already swiped, plus a short history for undo.
struct SwipeDeck: Codable, Equatable, Sendable {
    static let maxHistory = 50

    private(set) var seen: Set<String> = []
    private(set) var history: [SwipeRecord] = []

    /// Cards still to show for a filter, in catalogue order. The first element is the top card.
    func cards(from products: [Product], filter: ProductFilter) -> [Product] {
        products.filter { filter.matches($0) && !seen.contains($0.id) }
    }

    var canUndo: Bool { !history.isEmpty }

    mutating func record(_ record: SwipeRecord) {
        seen.insert(record.productID)
        history.append(record)
        if history.count > Self.maxHistory {
            history.removeFirst(history.count - Self.maxHistory)
        }
    }

    /// Removes the most recent swipe so its card comes back to the top of the deck.
    mutating func undo() -> SwipeRecord? {
        guard let last = history.popLast() else { return nil }
        seen.remove(last.productID)
        return last
    }

    /// Brings back every card in `productIDs` (e.g. everything in the current filter).
    mutating func reset(productIDs: Set<String>) {
        seen.subtract(productIDs)
        history.removeAll { productIDs.contains($0.productID) }
    }
}
