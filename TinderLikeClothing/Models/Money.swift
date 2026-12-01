import Foundation

/// Prices are stored as whole minor units (cents) so totals never pick up floating-point rounding errors.
enum Money {
    static func format(_ cents: Int, currencyCode: String = StoreConfig.currencyCode) -> String {
        (Decimal(cents) / 100).formatted(.currency(code: currencyCode))
    }
}
