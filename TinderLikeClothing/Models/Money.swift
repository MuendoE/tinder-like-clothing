import Foundation

/// Prices are stored as whole minor units (cents) so totals never pick up floating-point rounding errors.
enum Money {
    /// Formats the number part ("2,699.99"). Currency style isn't used because it inserts a space after
    /// letter symbols like "R", and it would show "ZAR" instead of "R" on phones set to other regions.
    /// NumberFormatter is thread-safe for formatting.
    private static let numberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        formatter.groupingSeparator = ","
        formatter.groupingSize = 3
        formatter.decimalSeparator = "."
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    /// Formats like South African online shops ("R549.99", "R2,699.99"), whatever region the phone is set to.
    static func format(_ cents: Int) -> String {
        let amount = NSDecimalNumber(decimal: Decimal(abs(cents)) / 100)
        let number = numberFormatter.string(from: amount) ?? "\(abs(cents) / 100)"
        return (cents < 0 ? "-" : "") + StoreConfig.currencySymbol + number
    }
}
