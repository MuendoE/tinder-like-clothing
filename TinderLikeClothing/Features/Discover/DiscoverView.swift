import SwiftUI

/// The swipe screen: filters on top, a stack of product cards, and the action buttons.
struct DiscoverView: View {
    @Environment(ShopStore.self) private var store
    @State private var command: CardCommand?
    @State private var sizePickerProduct: Product?
    @State private var detailProduct: Product?
    @State private var toast: Toast?
    /// True while a card is animating off screen. The buttons wait for it so they always act on the card you can see.
    @State private var swipeInFlight = false

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            VStack(spacing: 12) {
                FilterBar(filter: $store.filter)
                content
                    .frame(maxHeight: .infinity)
                controls
                    .padding(.bottom, 10)
            }
            .background(Theme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { BrandTitle() }
            }
            .overlay(alignment: .top) {
                if let toast {
                    ToastView(toast: toast)
                        .padding(.top, 6)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .sheet(item: $sizePickerProduct) { product in
                SizePickerSheet(product: product) { size in
                    if store.deckCards.first?.id == product.id && !swipeInFlight {
                        command = .bag(size: size)
                    } else {
                        // The card moved on while the sheet was open; add exactly what the sheet showed.
                        store.addToBag(product, size: size)
                        showToast(Toast(message: "Added to bag · Size \(size)", systemImage: "bag.fill"))
                    }
                }
            }
            .onChange(of: store.deckCards.first?.id) {
                // A filter change or undo replaced the top card, so nothing is mid-flight any more.
                swipeInFlight = false
            }
            .sheet(item: $detailProduct) { product in
                ProductDetailView(product: product)
            }
            .sensoryFeedback(.impact(weight: .light), trigger: store.deck.history.count)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch store.loadState {
        case .loading:
            ProgressView()
                .tint(Theme.crimson)
                .controlSize(.large)
        case .failed(let message):
            EmptyStateView(systemImage: "exclamationmark.triangle.fill", title: "Couldn't load products", message: message) {
                Button("Try again") {
                    Task { await store.loadCatalog() }
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        case .loaded:
            let cards = store.deckCards
            if cards.isEmpty {
                emptyDeck
            } else {
                CardStack(
                    cards: Array(cards.prefix(3)),
                    command: $command,
                    onSwipeStarted: { swipeInFlight = true },
                    onSwiped: handleSwiped,
                    onShowDetails: { detailProduct = $0 }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            }
        }
    }

    @ViewBuilder
    private var emptyDeck: some View {
        let filter = store.filter
        if !store.products.contains(where: filter.matches) {
            EmptyStateView(
                systemImage: "magnifyingglass",
                title: "Nothing here yet",
                message: "We don't have any \(filter.summary) right now. Try another filter."
            ) {
                Button("Clear filters") {
                    withAnimation(.snappy) { store.filter = ProductFilter() }
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        } else {
            allSwipedState(filter: filter)
        }
    }

    private func allSwipedState(filter: ProductFilter) -> some View {
        let scope = filter.isActive ? "everything in \(filter.summary)" : "everything"
        return EmptyStateView(
            systemImage: "hanger",
            title: "You're all caught up",
            message: "You've swiped through \(scope). New pieces land here as soon as they arrive."
        ) {
            if filter.isActive {
                Button("Clear filters") {
                    withAnimation(.snappy) { store.filter = ProductFilter() }
                }
                .buttonStyle(PrimaryButtonStyle())
                Button("Start over") {
                    withAnimation(.spring) { store.resetDeck() }
                }
                .buttonStyle(SecondaryButtonStyle())
            } else {
                Button("Start over") {
                    withAnimation(.spring) { store.resetDeck() }
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
    }

    private var controls: some View {
        let top = store.loadState == .loaded ? store.deckCards.first : nil
        // Taps during the short fly-away are ignored (rather than disabling the buttons, which would flicker).
        return HStack(spacing: 18) {
            RoundActionButton(systemImage: "arrow.uturn.backward", accessibilityLabel: "Undo last swipe", diameter: 48, style: .outline(Theme.muted)) {
                guard !swipeInFlight else { return }
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    _ = store.undoLastSwipe()
                }
            }
            .disabled(!store.canUndo)

            RoundActionButton(systemImage: "xmark", accessibilityLabel: "Pass", style: .outline(Theme.ink)) {
                guard !swipeInFlight else { return }
                command = .pass
            }
            .disabled(top == nil)

            RoundActionButton(systemImage: "bag.fill", accessibilityLabel: "Add to bag", diameter: 48) {
                guard !swipeInFlight, let top else { return }
                if top.isOneSize {
                    command = .bag(size: top.sizes.first ?? "One Size")
                } else {
                    sizePickerProduct = top
                }
            }
            .disabled(top == nil)

            RoundActionButton(systemImage: "heart.fill", accessibilityLabel: "Want", style: .filled) {
                guard !swipeInFlight else { return }
                command = .want
            }
            .disabled(top == nil)
        }
    }

    private func handleSwiped(_ product: Product, _ command: CardCommand) {
        swipeInFlight = false
        switch command {
        case .pass:
            store.swipe(product, decision: .pass)
        case .want:
            store.swipe(product, decision: .want)
            showToast(Toast(message: "Saved to wishlist", systemImage: "heart.fill"))
        case .bag(let size):
            store.swipe(product, decision: .bag, size: size)
            let detail = product.isOneSize ? "" : " · Size \(size)"
            showToast(Toast(message: "Added to bag\(detail)", systemImage: "bag.fill"))
        }
    }

    private func showToast(_ newToast: Toast) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { toast = newToast }
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            if toast?.id == newToast.id {
                withAnimation(.easeOut(duration: 0.25)) { toast = nil }
            }
        }
    }
}

struct Toast: Identifiable, Equatable {
    let id = UUID()
    let message: String
    let systemImage: String
}

struct ToastView: View {
    let toast: Toast

    var body: some View {
        Label(toast.message, systemImage: toast.systemImage)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Theme.crimsonGradient, in: Capsule())
            .shadow(color: Theme.crimson.opacity(0.35), radius: 10, y: 4)
            .accessibilityAddTraits(.updatesFrequently)
    }
}

#Preview {
    let store = ShopStore(repository: BundledProductRepository(), payments: DemoPaymentService(), persistence: InMemoryShopPersistence())
    return DiscoverView()
        .environment(store)
        .environment(AppRouter())
        .task { await store.loadCatalog() }
}
