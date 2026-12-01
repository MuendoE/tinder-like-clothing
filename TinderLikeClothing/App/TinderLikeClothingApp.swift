import SwiftUI

@main
struct TinderLikeClothingApp: App {
    @State private var store: ShopStore
    @State private var router = AppRouter()

    init() {
        let persistence = FileShopPersistence()
        // Launch with `--reset-state` (e.g. from the Xcode scheme) to start with an empty wishlist, bag and deck.
        if ProcessInfo.processInfo.arguments.contains("--reset-state") {
            persistence.erase()
        }
        _store = State(initialValue: ShopStore(
            repository: BundledProductRepository(),
            payments: DemoPaymentService(),
            persistence: persistence
        ))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(router)
                .tint(Theme.crimson)
                .preferredColorScheme(.light)
                .task {
                    if store.products.isEmpty {
                        await store.loadCatalog()
                    }
                }
        }
    }
}
