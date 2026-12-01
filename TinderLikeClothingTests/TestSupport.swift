import Foundation
@testable import TinderLikeClothing

func makeProduct(
    _ id: String,
    department: Department = .men,
    category: ProductCategory = .tops,
    priceCents: Int = 10_00,
    sizes: [String] = ["S", "M", "L"]
) -> Product {
    Product(
        id: id,
        name: "Item \(id)",
        brand: "Test Brand",
        priceCents: priceCents,
        department: department,
        category: category,
        sizes: sizes,
        colorName: "Crimson",
        colorHex: "DC143C",
        details: "",
        imageURLs: []
    )
}

struct StubProductRepository: ProductRepository {
    let products: [Product]

    func fetchProducts() async throws -> [Product] { products }
}

struct InstantPaymentService: PaymentService {
    func charge(amountCents: Int, currencyCode: String, method: PaymentMethod) async throws -> PaymentReceipt {
        PaymentReceipt(reference: "TEST-1", amountCents: amountCents)
    }
}

struct DecliningPaymentService: PaymentService {
    func charge(amountCents: Int, currencyCode: String, method: PaymentMethod) async throws -> PaymentReceipt {
        throw PaymentError.declined
    }
}

extension CheckoutForm {
    static var complete: CheckoutForm {
        var form = CheckoutForm()
        form.fullName = "Sam Shopper"
        form.email = "sam@example.com"
        form.addressLine = "1 High Street"
        form.city = "Springfield"
        form.postcode = "12345"
        form.country = "Wonderland"
        return form
    }
}
