import Foundation

enum DepartmentFilter: String, Codable, CaseIterable, Identifiable, Sendable {
    case all, men, women

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "All"
        case .men: "Men"
        case .women: "Women"
        }
    }

    /// Unisex pieces show up under both Men and Women.
    func includes(_ department: Department) -> Bool {
        switch self {
        case .all: true
        case .men: department == .men || department == .unisex
        case .women: department == .women || department == .unisex
        }
    }
}

struct ProductFilter: Equatable, Codable, Sendable {
    var department: DepartmentFilter = .all
    var category: ProductCategory? = nil

    func matches(_ product: Product) -> Bool {
        department.includes(product.department) && (category == nil || product.category == category)
    }

    var isActive: Bool { department != .all || category != nil }

    /// Human-readable description, e.g. "Men · Trousers".
    var summary: String {
        switch (department, category) {
        case (.all, nil): "everything"
        case (.all, let category?): category.title
        case (let department, nil): department.title
        case (let department, let category?): "\(department.title) · \(category.title)"
        }
    }
}
