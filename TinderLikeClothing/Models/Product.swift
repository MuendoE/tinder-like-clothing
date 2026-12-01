import Foundation

enum Department: String, Codable, CaseIterable, Identifiable, Sendable {
    case men, women, unisex

    var id: String { rawValue }

    var title: String {
        switch self {
        case .men: "Men"
        case .women: "Women"
        case .unisex: "Unisex"
        }
    }
}

enum ProductCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case tops, trousers, dresses, outerwear, shoes, accessories

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    /// SF Symbol used for illustrated artwork when a product has no photos.
    /// Trousers have no SF Symbol, so `ProductArtwork` draws them with a custom shape.
    var defaultArtworkSymbol: String {
        switch self {
        case .tops: "tshirt.fill"
        case .trousers: "tshirt.fill"
        case .dresses: "figure.stand.dress"
        case .outerwear: "jacket.fill"
        case .shoes: "shoe.fill"
        case .accessories: "handbag.fill"
        }
    }
}

struct Product: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let name: String
    let brand: String
    let priceCents: Int
    let department: Department
    let category: ProductCategory
    let sizes: [String]
    let colorName: String
    let colorHex: String
    let details: String
    let imageURLs: [URL]
    /// Optional SF Symbol override for illustrated (photo-less) products.
    var artworkSymbol: String? = nil

    var formattedPrice: String { Money.format(priceCents) }

    /// Products sold in a single size skip the size picker.
    var isOneSize: Bool { sizes.count <= 1 }
}
