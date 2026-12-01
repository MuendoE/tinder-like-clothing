import Foundation

/// One place to rebrand the app for a specific store.
enum StoreConfig {
    /// Shown in the navigation bar and confirmation screens.
    /// The home-screen name is `INFOPLIST_KEY_CFBundleDisplayName` in the project build settings.
    static let storeName = "Crimson Closet"

    /// ISO 4217 code for every price in the app (South African rand).
    static let currencyCode = "ZAR"
    /// Shown before every price, e.g. "R549.99". Prices look the same whatever region the phone is set to.
    static let currencySymbol = "R"

    /// Orders at or above this subtotal get free standard delivery (R750).
    static let freeDeliveryThresholdCents = 750_00
    static let standardDeliveryCents = 99_00
    static let expressDeliveryCents = 199_00
}
