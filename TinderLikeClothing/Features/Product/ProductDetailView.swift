import SwiftUI

/// Full product page shown as a sheet from the deck or the wishlist.
struct ProductDetailView: View {
    let product: Product

    @Environment(ShopStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSize: String?
    @State private var justAdded = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    gallery
                        .frame(height: 380)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    VStack(alignment: .leading, spacing: 6) {
                        Text(product.brand.uppercased())
                            .font(.caption.weight(.semibold))
                            .tracking(1.2)
                            .foregroundStyle(Theme.muted)
                        Text(product.name)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Theme.ink)
                        Text(product.formattedPrice)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(Theme.crimson)
                    }

                    HStack(spacing: 8) {
                        InfoChip(text: product.department.title, systemImage: "person.fill")
                        InfoChip(text: product.category.title, systemImage: "tag.fill")
                        InfoChip(text: product.colorName, systemImage: "paintpalette.fill")
                    }

                    Text(product.details)
                        .font(.body)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 10) {
                        Text(product.isOneSize ? "Size" : "Choose your size")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                        SizeGrid(sizes: product.sizes, selection: $selectedSize)
                    }
                }
                .padding(20)
            }
            .background(Theme.background)
            .safeAreaInset(edge: .bottom) { actionBar }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .accessibilityLabel("Close")
                }
            }
            .onAppear {
                if product.isOneSize { selectedSize = product.sizes.first }
            }
            .onChange(of: selectedSize) { justAdded = false }
            .sensoryFeedback(.success, trigger: justAdded) { _, new in new }
        }
        .tint(Theme.crimson)
    }

    @ViewBuilder
    private var gallery: some View {
        if product.imageURLs.count > 1 {
            TabView {
                ForEach(product.imageURLs.indices, id: \.self) { index in
                    ProductImageView(product: product, imageIndex: index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
        } else {
            ProductImageView(product: product)
        }
    }

    private var actionBar: some View {
        let isWishlisted = store.isWishlisted(product)
        return HStack(spacing: 12) {
            Button {
                withAnimation(.snappy) { store.toggleWishlist(product) }
            } label: {
                Image(systemName: isWishlisted ? "heart.fill" : "heart")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Theme.crimson)
                    .frame(width: 54, height: 54)
                    .background(Theme.crimsonTint, in: Circle())
            }
            .buttonStyle(PressScaleButtonStyle())
            .accessibilityLabel(isWishlisted ? "Remove from wishlist" : "Save to wishlist")

            Button {
                guard let selectedSize else { return }
                store.addToBag(product, size: selectedSize)
                justAdded = true
            } label: {
                Label(justAdded ? "Added to bag" : "Add to bag", systemImage: justAdded ? "checkmark" : "bag.fill")
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(selectedSize == nil)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.white)
    }
}

struct InfoChip: View {
    let text: String
    let systemImage: String

    var body: some View {
        Label(text, systemImage: systemImage)
            .font(.caption.weight(.semibold))
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Theme.surface, in: Capsule())
            .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
    }
}
