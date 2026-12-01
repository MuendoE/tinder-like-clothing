import Foundation
import Testing
@testable import TinderLikeClothing

@Suite("Money")
struct MoneyTests {
    @Test(arguments: [
        (54_999, "R549.99"),
        (269_999, "R2,699.99"),
        (99_00, "R99.00"),
        (0, "R0.00"),
        (1_000_000_00, "R1,000,000.00"),
    ])
    func formatsAsRand(cents: Int, expected: String) {
        #expect(Money.format(cents) == expected)
    }
}

@Suite("Product filter")
struct ProductFilterTests {
    let mensShirt = makeProduct("m", department: .men, category: .tops)
    let womensDress = makeProduct("w", department: .women, category: .dresses)
    let unisexTrousers = makeProduct("u", department: .unisex, category: .trousers)

    @Test func allShowsEverything() {
        let filter = ProductFilter()
        #expect([mensShirt, womensDress, unisexTrousers].allSatisfy(filter.matches))
        #expect(!filter.isActive)
    }

    @Test func menIncludesUnisexButNotWomen() {
        let filter = ProductFilter(department: .men)
        #expect(filter.matches(mensShirt))
        #expect(filter.matches(unisexTrousers))
        #expect(!filter.matches(womensDress))
    }

    @Test func womenIncludesUnisexButNotMen() {
        let filter = ProductFilter(department: .women)
        #expect(filter.matches(womensDress))
        #expect(filter.matches(unisexTrousers))
        #expect(!filter.matches(mensShirt))
    }

    @Test func categoryNarrowsWithinDepartment() {
        let filter = ProductFilter(department: .men, category: .trousers)
        #expect(filter.matches(unisexTrousers))
        #expect(!filter.matches(mensShirt))
        #expect(filter.summary == "Men · Trousers")
    }
}

@Suite("Swipe deck")
struct SwipeDeckTests {
    let products = (1...4).map { makeProduct("p\($0)") }

    @Test func swipedCardsLeaveTheDeck() {
        var deck = SwipeDeck()
        deck.record(SwipeRecord(productID: "p1", decision: .pass))
        deck.record(SwipeRecord(productID: "p2", decision: .want))
        #expect(deck.cards(from: products, filter: ProductFilter()).map(\.id) == ["p3", "p4"])
    }

    @Test func undoBringsTheLastCardBackOnTop() {
        var deck = SwipeDeck()
        deck.record(SwipeRecord(productID: "p1", decision: .pass))
        deck.record(SwipeRecord(productID: "p2", decision: .want))
        let undone = deck.undo()
        #expect(undone?.productID == "p2")
        #expect(deck.cards(from: products, filter: ProductFilter()).first?.id == "p2")
        #expect(deck.canUndo)
    }

    @Test func undoOnEmptyHistoryDoesNothing() {
        var deck = SwipeDeck()
        #expect(deck.undo() == nil)
        #expect(!deck.canUndo)
    }

    @Test func resetOnlyBringsBackTheGivenProducts() {
        var deck = SwipeDeck()
        for id in ["p1", "p2", "p3"] { deck.record(SwipeRecord(productID: id, decision: .pass)) }
        deck.reset(productIDs: ["p1", "p2"])
        #expect(deck.cards(from: products, filter: ProductFilter()).map(\.id) == ["p1", "p2", "p4"])
    }

    @Test func historyIsCapped() {
        var deck = SwipeDeck()
        for i in 0..<(SwipeDeck.maxHistory + 10) {
            deck.record(SwipeRecord(productID: "x\(i)", decision: .pass))
        }
        #expect(deck.history.count == SwipeDeck.maxHistory)
    }
}

@Suite("Bag")
struct BagTests {
    @Test func sameProductAndSizeIncreasesQuantity() {
        var bag = Bag()
        bag.add(productID: "p1", size: "M")
        bag.add(productID: "p1", size: "M")
        #expect(bag.items.count == 1)
        #expect(bag.totalQuantity == 2)
    }

    @Test func differentSizesAreSeparateLines() {
        var bag = Bag()
        bag.add(productID: "p1", size: "M")
        bag.add(productID: "p1", size: "L")
        #expect(bag.items.count == 2)
    }

    @Test func quantityIsCapped() {
        var bag = Bag()
        bag.add(productID: "p1", size: "M", quantity: 50)
        #expect(bag.totalQuantity == Bag.maxQuantityPerItem)
        bag.setQuantity(99, forItemID: "p1#M")
        #expect(bag.totalQuantity == Bag.maxQuantityPerItem)
    }

    @Test func removingLastUnitDeletesTheLine() {
        var bag = Bag()
        bag.add(productID: "p1", size: "M", quantity: 2)
        bag.remove(productID: "p1", size: "M")
        #expect(bag.totalQuantity == 1)
        bag.remove(productID: "p1", size: "M")
        #expect(bag.isEmpty)
    }

    @Test func settingQuantityToZeroDeletesTheLine() {
        var bag = Bag()
        bag.add(productID: "p1", size: "M")
        bag.setQuantity(0, forItemID: "p1#M")
        #expect(bag.isEmpty)
    }

    @Test func subtotalUsesCataloguePrices() {
        var bag = Bag()
        bag.add(productID: "a", size: "M", quantity: 2)
        bag.add(productID: "b", size: "One Size")
        bag.add(productID: "gone", size: "M")
        let catalog = [
            "a": makeProduct("a", priceCents: 25_00),
            "b": makeProduct("b", priceCents: 9_99),
        ]
        #expect(bag.subtotalCents(catalog: catalog) == 59_99)
    }
}

@Suite("Checkout")
struct CheckoutTests {
    @Test func standardDeliveryIsFreeFromTheThreshold() {
        let threshold = StoreConfig.freeDeliveryThresholdCents
        #expect(DeliveryOption.standard.costCents(forSubtotal: threshold - 1) == StoreConfig.standardDeliveryCents)
        #expect(DeliveryOption.standard.costCents(forSubtotal: threshold) == 0)
    }

    @Test func expressIsAlwaysCharged() {
        #expect(DeliveryOption.express.costCents(forSubtotal: 1_000_00) == StoreConfig.expressDeliveryCents)
    }

    @Test func pricingAddsDeliveryToSubtotal() {
        let pricing = OrderPricing(subtotalCents: 50_00, delivery: .express)
        #expect(pricing.totalCents == 50_00 + StoreConfig.expressDeliveryCents)
    }

    @Test func emptyFormListsEveryRequiredField() {
        let form = CheckoutForm()
        #expect(form.missingFields == ["Full name", "Email", "Address", "City", "Postcode", "Country"])
        #expect(!form.isValid)
    }

    @Test func phoneIsOptional() {
        var form = CheckoutForm.complete
        form.phone = ""
        #expect(form.isValid)
    }

    @Test(arguments: [
        ("sam@example.com", true),
        ("  sam@example.co.uk ", true),
        ("sam@example", false),
        ("sam.example.com", false),
        ("@example.com", false),
        ("sam@.com", false),
        ("sam @example.com", false),
    ])
    func emailCheck(email: String, isValid: Bool) {
        var form = CheckoutForm.complete
        form.email = email
        #expect(form.isEmailValid == isValid)
    }
}
