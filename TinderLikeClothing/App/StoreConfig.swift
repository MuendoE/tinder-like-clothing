import Foundation

/// One place to rebrand the app for a specific store.
enum StoreConfig {
    /// Shown in the navigation bar and confirmation screens.
    /// The home-screen name is `INFOPLIST_KEY_CFBundleDisplayName` in the project build settings.
    static let storeName = "Crimson Closet"

    /// ISO 4217 code used to format every price in the app.
    static let currencyCode = "USD"

    /// Orders at or above this subtotal get free standard delivery.
    static let freeDeliveryThresholdCents = 100_00
    static let standardDeliveryCents = 4_99
    static let expressDeliveryCents = 12_99
}
