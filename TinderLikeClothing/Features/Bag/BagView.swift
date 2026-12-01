import SwiftUI

/// The shopping bag, leading into checkout.
struct BagView: View {
    @Environment(ShopStore.self) private var store
    @Environment(AppRouter.self) private var router
    @State private var path: [BagRoute] = []
    @State private var placedOrder: Order?

    enum BagRoute: Hashable {
        case checkout
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.bagLines.isEmpty {
                    EmptyStateView(
                        systemImage: "bag",
                        title: "Your bag is empty",
                        message: "Tap the bag button while you swipe, or add pieces from your wishlist."
                    ) {
                        Button("Start swiping") { router.tab = .discover }
                            .buttonStyle(PrimaryButtonStyle())
                        if !store.wishlist.isEmpty {
                            Button("View wishlist") { router.tab = .wishlist }
                                .buttonStyle(SecondaryButtonStyle())
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    bagList
                }
            }
            .background(Theme.background)
            .navigationTitle("Bag")
            .navigationDestination(for: BagRoute.self) { _ in
                CheckoutView { order in
                    placedOrder = order
                    path = []
                }
            }
            .fullScreenCover(item: $placedOrder) { order in
                OrderConfirmationView(order: order)
            }
        }
    }

    private var bagList: some View {
        let subtotal = store.subtotalCents
        let remainingForFreeDelivery = StoreConfig.freeDeliveryThresholdCents - subtotal
        return List {
            Section {
                ForEach(store.bagLines) { line in
                    BagLineRow(line: line)
                }
                .onDelete { offsets in
                    let lines = store.bagLines
                    withAnimation {
                        for index in offsets { store.removeFromBag(lines[index]) }
                    }
                }
            }
            Section {
                if remainingForFreeDelivery > 0 {
                    Label("Add \(Money.format(remainingForFreeDelivery)) more for free standard delivery", systemImage: "shippingbox")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Theme.crimson)
                } else {
                    Label("You've unlocked free standard delivery", systemImage: "checkmark.seal.fill")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Theme.crimson)
                }
            }
            .listRowBackground(Theme.crimsonTint)
        }
        .listStyle(.plain)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                HStack {
                    Text("Subtotal (\(store.bagCount) \(store.bagCount == 1 ? "item" : "items"))")
                        .foregroundStyle(Theme.muted)
                    Spacer()
                    Text(Money.format(subtotal))
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                }
                NavigationLink(value: BagRoute.checkout) {
                    Label("Checkout", systemImage: "lock.fill")
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .padding(16)
            .background(.white)
            .overlay(alignment: .top) { Divider() }
        }
    }
}

struct BagLineRow: View {
    let line: BagLine
    @Environment(ShopStore.self) private var store

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ProductImageView(product: line.product)
                .frame(width: 76, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 5) {
                Text(line.product.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                Text(line.product.isOneSize ? line.product.colorName : "Size \(line.item.size) · \(line.product.colorName)")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                Text(Money.format(line.lineTotalCents))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Theme.crimson)
                QuantityStepper(quantity: line.item.quantity) { newQuantity in
                    withAnimation { store.setQuantity(newQuantity, for: line) }
                }
                .padding(.top, 2)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
    }
}

struct QuantityStepper: View {
    let quantity: Int
    let onChange: (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button {
                onChange(quantity - 1)
            } label: {
                Image(systemName: quantity == 1 ? "trash" : "minus")
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 36, height: 30)
            }
            .accessibilityLabel(quantity == 1 ? "Remove from bag" : "Decrease quantity")

            Text("\(quantity)")
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .frame(minWidth: 22)
                .accessibilityLabel("Quantity \(quantity)")

            Button {
                onChange(quantity + 1)
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 36, height: 30)
            }
            .disabled(quantity >= Bag.maxQuantityPerItem)
            .accessibilityLabel("Increase quantity")
        }
        .foregroundStyle(Theme.ink)
        .background(Theme.surface, in: Capsule())
        .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
        .buttonStyle(.borderless)
    }
}
