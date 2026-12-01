import Foundation
import Observation

/// A bag line joined with its product, ready to display.
struct BagLine: Identifiable, Equatable {
    let item: BagItem
    let product: Product

    var id: String { item.id }
    var lineTotalCents: Int { product.priceCents * item.quantity }
}

/// The app's single source of truth: catalogue, swipe deck, wishlist, bag and orders.
@MainActor
@Observable
final class ShopStore {
    enum LoadState: Equatable {
        case loading
        case loaded
        case failed(String)
    }

    private(set) var loadState: LoadState = .loading
    private(set) var products: [Product] = []
    private(set) var deck: SwipeDeck
    private(set) var wishlistIDs: [String]
    private(set) var bag: Bag
    private(set) var orders: [Order]

    var filter = ProductFilter()

    /// Prefilled from the last checkout.
    var checkoutForm: CheckoutForm {
        didSet { save() }
    }

    @ObservationIgnored private var productsByID: [String: Product] = [:]
    @ObservationIgnored private let repository: any ProductRepository
    @ObservationIgnored private let payments: any PaymentService
    @ObservationIgnored private let persistence: any ShopPersistence

    init(
        repository: any ProductRepository,
        payments: any PaymentService,
        persistence: any ShopPersistence
    ) {
        self.repository = repository
        self.payments = payments
        self.persistence = persistence
        let snapshot = persistence.load()
        deck = snapshot.deck
        wishlistIDs = snapshot.wishlistIDs
        bag = snapshot.bag
        orders = snapshot.orders
        checkoutForm = snapshot.checkoutForm
    }

    // MARK: Catalogue

    func loadCatalog() async {
        loadState = .loading
        do {
            let fetched = try await repository.fetchProducts()
            products = fetched
            productsByID = Dictionary(fetched.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            loadState = .loaded
        } catch {
            loadState = .failed(error.localizedDescription)
        }
    }

    func product(id: String) -> Product? {
        productsByID[id]
    }

    // MARK: Swiping

    /// Cards left to swipe for the current filter. The first one is on top.
    var deckCards: [Product] {
        deck.cards(from: products, filter: filter)
    }

    var canUndo: Bool { deck.canUndo }

    func swipe(_ product: Product, decision: SwipeDecision, size: String? = nil) {
        var record = SwipeRecord(productID: product.id, decision: decision)
        switch decision {
        case .pass:
            break
        case .want:
            if !wishlistIDs.contains(product.id) {
                wishlistIDs.insert(product.id, at: 0)
                record.addedToWishlist = true
            }
        case .bag:
            let chosenSize = size ?? product.sizes.first ?? "One Size"
            bag.add(productID: product.id, size: chosenSize)
            record.bagSize = chosenSize
        }
        deck.record(record)
        save()
    }

    /// Reverses the last swipe and returns its product so it can go back on top of the deck.
    @discardableResult
    func undoLastSwipe() -> Product? {
        guard let record = deck.undo() else { return nil }
        if record.addedToWishlist {
            wishlistIDs.removeAll { $0 == record.productID }
        }
        if record.decision == .bag, let size = record.bagSize {
            bag.remove(productID: record.productID, size: size)
        }
        // Make sure the returning card is visible under the current filter.
        if let product = productsByID[record.productID], !filter.matches(product) {
            filter = ProductFilter()
        }
        save()
        return productsByID[record.productID]
    }

    /// Brings back every card in the current filter.
    func resetDeck() {
        let ids = Set(products.filter(filter.matches).map(\.id))
        deck.reset(productIDs: ids)
        save()
    }

    // MARK: Wishlist

    var wishlist: [Product] {
        wishlistIDs.compactMap { productsByID[$0] }
    }

    func isWishlisted(_ product: Product) -> Bool {
        wishlistIDs.contains(product.id)
    }

    func toggleWishlist(_ product: Product) {
        if isWishlisted(product) {
            wishlistIDs.removeAll { $0 == product.id }
        } else {
            wishlistIDs.insert(product.id, at: 0)
        }
        save()
    }

    func removeFromWishlist(_ product: Product) {
        wishlistIDs.removeAll { $0 == product.id }
        save()
    }

    // MARK: Bag

    var bagLines: [BagLine] {
        bag.items.compactMap { item in
            productsByID[item.productID].map { BagLine(item: item, product: $0) }
        }
    }

    var bagCount: Int { bag.totalQuantity }

    var subtotalCents: Int { bag.subtotalCents(catalog: productsByID) }

    func addToBag(_ product: Product, size: String) {
        bag.add(productID: product.id, size: size)
        save()
    }

    func setQuantity(_ quantity: Int, for line: BagLine) {
        bag.setQuantity(quantity, forItemID: line.id)
        save()
    }

    func removeFromBag(_ line: BagLine) {
        bag.removeItem(id: line.id)
        save()
    }

    // MARK: Checkout

    func pricing(for delivery: DeliveryOption) -> OrderPricing {
        OrderPricing(subtotalCents: subtotalCents, delivery: delivery)
    }

    /// Takes payment, records the order and empties the bag.
    func placeOrder() async throws -> Order {
        let form = checkoutForm
        let lines = bagLines
        guard !lines.isEmpty else { throw PaymentError.invalidAmount }
        guard form.isValid else { throw CheckoutError.incompleteForm(form.missingFields) }

        let pricing = OrderPricing(subtotalCents: lines.reduce(0) { $0 + $1.lineTotalCents }, delivery: form.delivery)
        let receipt = try await payments.charge(
            amountCents: pricing.totalCents,
            currencyCode: StoreConfig.currencyCode,
            method: form.payment
        )

        let order = Order(
            id: Order.makeNumber(),
            placedAt: .now,
            lines: lines.map {
                OrderLine(product: $0.product, size: $0.item.size, quantity: $0.item.quantity, unitPriceCents: $0.product.priceCents)
            },
            pricing: pricing,
            delivery: form.delivery,
            payment: form.payment,
            shipTo: form.shippingAddress,
            email: form.email.trimmingCharacters(in: .whitespacesAndNewlines),
            paymentReference: receipt.reference
        )
        orders.insert(order, at: 0)
        bag.removeAll()
        save()
        return order
    }

    // MARK: Persistence

    private func save() {
        persistence.save(ShopSnapshot(
            deck: deck,
            wishlistIDs: wishlistIDs,
            bag: bag,
            orders: orders,
            checkoutForm: checkoutForm
        ))
    }
}

enum CheckoutError: LocalizedError, Equatable {
    case incompleteForm([String])

    var errorDescription: String? {
        switch self {
        case .incompleteForm(let fields):
            fields.isEmpty
                ? "Please check your email address."
                : "Please fill in: \(fields.joined(separator: ", "))."
        }
    }
}
