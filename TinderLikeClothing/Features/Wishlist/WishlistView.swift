import SwiftUI

/// Everything the shopper swiped right on.
struct WishlistView: View {
    @Environment(ShopStore.self) private var store
    @Environment(AppRouter.self) private var router
    @State private var detailProduct: Product?

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        NavigationStack {
            Group {
                if store.wishlist.isEmpty {
                    EmptyStateView(
                        systemImage: "heart",
                        title: "Nothing saved yet",
                        message: "Swipe right on pieces you love and they'll wait for you here."
                    ) {
                        Button("Start swiping") { router.tab = .discover }
                            .buttonStyle(PrimaryButtonStyle())
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(store.wishlist) { product in
                                Button {
                                    detailProduct = product
                                } label: {
                                    WishlistCell(product: product) {
                                        withAnimation(.snappy) { store.removeFromWishlist(product) }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .background(Theme.background)
            .navigationTitle("Wishlist")
            .sheet(item: $detailProduct) { product in
                ProductDetailView(product: product)
            }
        }
    }
}

struct WishlistCell: View {
    let product: Product
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Color.clear
                .aspectRatio(0.8, contentMode: .fit)
                .overlay { ProductImageView(product: product) }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(alignment: .topTrailing) {
                    Button(action: onRemove) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Theme.crimson)
                            .frame(width: 34, height: 34)
                            .background(.white, in: Circle())
                            .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
                    }
                    .buttonStyle(PressScaleButtonStyle())
                    .padding(8)
                    .accessibilityLabel("Remove \(product.name) from wishlist")
                }

            Text(product.brand.uppercased())
                .font(.caption2.weight(.semibold))
                .tracking(1)
                .foregroundStyle(Theme.muted)
            Text(product.name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)
            Text(product.formattedPrice)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Theme.crimson)
        }
        .contentShape(Rectangle())
    }
}
