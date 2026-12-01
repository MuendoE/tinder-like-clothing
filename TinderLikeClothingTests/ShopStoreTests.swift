import Foundation
import Testing
@testable import TinderLikeClothing

@MainActor
@Suite("Shop store")
struct ShopStoreTests {
    let shirt = makeProduct("shirt", department: .men, category: .tops, priceCents: 30_00)
    let dress = makeProduct("dress", department: .women, category: .dresses, priceCents: 80_00)
    let cap = makeProduct("cap", department: .unisex, category: .accessories, priceCents: 20_00, sizes: ["One Size"])

    private func makeStore(
        payments: any PaymentService = InstantPaymentService(),
        persistence: InMemoryShopPersistence = InMemoryShopPersistence()
    ) async -> ShopStore {
        let store = ShopStore(
            repository: StubProductRepository(products: [shirt, dress, cap]),
            payments: payments,
            persistence: persistence
        )
        await store.loadCatalog()
        return store
    }

    @Test func loadsTheCatalogue() async {
        let store = await makeStore()
        #expect(store.loadState == .loaded)
        #expect(store.deckCards.map(\.id) == ["shirt", "dress", "cap"])
    }

    @Test func filterChangesTheDeck() async {
        let store = await makeStore()
        store.filter = ProductFilter(department: .women)
        #expect(store.deckCards.map(\.id) == ["dress", "cap"])
    }

    @Test func wantSavesToWishlistAndUndoRemovesIt() async {
        let store = await makeStore()
        store.swipe(shirt, decision: .want)
        #expect(store.wishlist.map(\.id) == ["shirt"])
        #expect(store.deckCards.first?.id == "dress")

        let restored = store.undoLastSwipe()
        #expect(restored?.id == "shirt")
        #expect(store.wishlist.isEmpty)
        #expect(store.deckCards.first?.id == "shirt")
    }

    @Test func undoKeepsItemsThatWereAlreadyWishlisted() async {
        let store = await makeStore()
        store.toggleWishlist(shirt)
        store.swipe(shirt, decision: .want)
        store.undoLastSwipe()
        #expect(store.isWishlisted(shirt))
    }

    @Test func bagSwipeAddsTheChosenSizeAndUndoTakesItOut() async {
        let store = await makeStore()
        store.swipe(shirt, decision: .bag, size: "L")
        #expect(store.bagLines.map(\.item.size) == ["L"])
        #expect(store.bagCount == 1)

        store.undoLastSwipe()
        #expect(store.bagCount == 0)
    }

    @Test func undoClearsAFilterThatWouldHideTheReturningCard() async {
        let store = await makeStore()
        store.swipe(shirt, decision: .pass)
        store.filter = ProductFilter(department: .women)
        store.undoLastSwipe()
        #expect(store.filter == ProductFilter())
        #expect(store.deckCards.first?.id == "shirt")
    }

    @Test func resetDeckOnlyAffectsTheCurrentFilter() async {
        let store = await makeStore()
        store.swipe(shirt, decision: .pass)
        store.swipe(dress, decision: .pass)
        store.filter = ProductFilter(department: .women)
        store.resetDeck()
        store.filter = ProductFilter()
        #expect(store.deckCards.map(\.id) == ["dress", "cap"])
    }

    @Test func placingAnOrderRecordsItAndEmptiesTheBag() async throws {
        let store = await makeStore()
        store.addToBag(shirt, size: "M")
        store.addToBag(shirt, size: "M")
        store.addToBag(cap, size: "One Size")
        store.checkoutForm = .complete
        store.checkoutForm.delivery = .standard

        let order = try await store.placeOrder()

        #expect(order.pricing.subtotalCents == 80_00)
        #expect(order.pricing.deliveryCents == StoreConfig.standardDeliveryCents)
        #expect(order.itemCount == 3)
        #expect(order.shipTo.fullName == "Sam Shopper")
        #expect(order.id.hasPrefix("CC-"))
        #expect(store.orders.first == order)
        #expect(store.bagLines.isEmpty)
    }

    @Test func incompleteFormIsRejectedAndBagIsKept() async {
        let store = await makeStore()
        store.addToBag(shirt, size: "M")
        store.checkoutForm = CheckoutForm()

        await #expect(throws: CheckoutError.self) {
            try await store.placeOrder()
        }
        #expect(store.bagCount == 1)
        #expect(store.orders.isEmpty)
    }

    @Test func declinedPaymentKeepsTheBag() async {
        let store = await makeStore(payments: DecliningPaymentService())
        store.addToBag(dress, size: "S")
        store.checkoutForm = .complete

        await #expect(throws: PaymentError.declined) {
            try await store.placeOrder()
        }
        #expect(store.bagCount == 1)
        #expect(store.orders.isEmpty)
    }

    @Test func emptyBagCannotBeCheckedOut() async {
        let store = await makeStore()
        store.checkoutForm = .complete
        await #expect(throws: PaymentError.invalidAmount) {
            try await store.placeOrder()
        }
    }

    @Test func stateSurvivesARestart() async {
        let persistence = InMemoryShopPersistence()
        let first = await makeStore(persistence: persistence)
        first.swipe(shirt, decision: .want)
        first.swipe(dress, decision: .bag, size: "S")
        first.checkoutForm.fullName = "Sam Shopper"

        let second = await makeStore(persistence: persistence)
        #expect(second.wishlist.map(\.id) == ["shirt"])
        #expect(second.bagCount == 1)
        #expect(second.deckCards.map(\.id) == ["cap"])
        #expect(second.checkoutForm.fullName == "Sam Shopper")
    }
}

@Suite("Bundled catalogue")
struct BundledCatalogTests {
    @Test func decodesWithUniqueIDsAndValidData() async throws {
        let products = try await BundledProductRepository().fetchProducts()
        #expect(products.count >= 30)
        #expect(Set(products.map(\.id)).count == products.count)
        #expect(products.allSatisfy { $0.priceCents > 0 && !$0.sizes.isEmpty })
    }

    @Test(arguments: [DepartmentFilter.men, .women])
    func everyCategoryHasProductsInEachDepartment(department: DepartmentFilter) async throws {
        let products = try await BundledProductRepository().fetchProducts()
        let expected = ProductCategory.allCases.filter { !(department == .men && $0 == .dresses) }
        for category in expected {
            let filter = ProductFilter(department: department, category: category)
            #expect(products.contains(where: filter.matches), "No \(category.title) for \(department.title)")
        }
    }
}
