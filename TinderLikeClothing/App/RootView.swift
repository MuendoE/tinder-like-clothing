import SwiftUI

enum AppTab: Hashable {
    case discover, wishlist, bag, orders
}

/// Lets any screen switch tabs (e.g. "Start swiping" from an empty bag).
@MainActor
@Observable
final class AppRouter {
    var tab: AppTab = .discover
}

struct RootView: View {
    @Environment(ShopStore.self) private var store
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.tab) {
            Tab("Discover", systemImage: "rectangle.stack.fill", value: AppTab.discover) {
                DiscoverView()
            }
            Tab("Wishlist", systemImage: "heart.fill", value: AppTab.wishlist) {
                WishlistView()
            }
            Tab("Bag", systemImage: "bag.fill", value: AppTab.bag) {
                BagView()
            }
            .badge(store.bagCount)
            Tab("Orders", systemImage: "shippingbox.fill", value: AppTab.orders) {
                OrdersView()
            }
        }
    }
}
