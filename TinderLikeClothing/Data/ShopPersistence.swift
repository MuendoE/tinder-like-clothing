import Foundation

/// Everything about the shopper that survives an app restart.
struct ShopSnapshot: Codable, Equatable, Sendable {
    var deck = SwipeDeck()
    var wishlistIDs: [String] = []
    var bag = Bag()
    var orders: [Order] = []
    var checkoutForm = CheckoutForm()
}

protocol ShopPersistence: Sendable {
    func load() -> ShopSnapshot
    func save(_ snapshot: ShopSnapshot)
}

/// Saves the snapshot as JSON in Application Support. Kept on the device only.
struct FileShopPersistence: ShopPersistence {
    let fileURL: URL

    init(fileName: String = "shop-state.json") {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        fileURL = directory.appendingPathComponent(fileName)
    }

    func load() -> ShopSnapshot {
        guard let data = try? Data(contentsOf: fileURL),
              let snapshot = try? JSONDecoder().decode(ShopSnapshot.self, from: data)
        else { return ShopSnapshot() }
        return snapshot
    }

    func save(_ snapshot: ShopSnapshot) {
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(snapshot)
            try data.write(to: fileURL, options: [.atomic, .completeFileProtection])
        } catch {
            print("Failed to save shop state: \(error)")
        }
    }

    func erase() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}

/// For tests and SwiftUI previews.
final class InMemoryShopPersistence: ShopPersistence, @unchecked Sendable {
    private let lock = NSLock()
    private var snapshot: ShopSnapshot

    init(_ snapshot: ShopSnapshot = ShopSnapshot()) {
        self.snapshot = snapshot
    }

    func load() -> ShopSnapshot {
        lock.withLock { snapshot }
    }

    func save(_ snapshot: ShopSnapshot) {
        lock.withLock { self.snapshot = snapshot }
    }
}
