import Foundation

/// Where the catalogue comes from. Swap `BundledProductRepository` for one that calls your
/// store's backend (Shopify, WooCommerce, Firebase, your own API) without touching any screens.
protocol ProductRepository: Sendable {
    func fetchProducts() async throws -> [Product]
}

enum CatalogError: LocalizedError {
    case missingResource(String)

    var errorDescription: String? {
        switch self {
        case .missingResource(let name): "The product catalogue (\(name).json) is missing from the app bundle."
        }
    }
}

/// Reads the demo catalogue shipped inside the app (`Resources/catalog.json`).
struct BundledProductRepository: ProductRepository {
    var resourceName = "catalog"

    func fetchProducts() async throws -> [Product] {
        guard let url = Bundle.main.url(forResource: resourceName, withExtension: "json") else {
            throw CatalogError.missingResource(resourceName)
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([Product].self, from: data)
    }
}
