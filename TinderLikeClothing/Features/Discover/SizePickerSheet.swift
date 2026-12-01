import SwiftUI

/// Bottom sheet shown when adding a multi-size item to the bag from the swipe deck.
struct SizePickerSheet: View {
    let product: Product
    var actionTitle = "Add to bag"
    let onConfirm: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedSize: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                ProductImageView(product: product)
                    .frame(width: 64, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.name)
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                    Text(product.formattedPrice)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.crimson)
                }
                Spacer(minLength: 0)
            }

            Text("Choose your size")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.muted)

            SizeGrid(sizes: product.sizes, selection: $selectedSize)

            Button(actionTitle) {
                guard let selectedSize else { return }
                dismiss()
                onConfirm(selectedSize)
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(selectedSize == nil)
        }
        .padding(24)
        .presentationDetents([.height(380)])
        .presentationDragIndicator(.visible)
        .onAppear {
            if product.isOneSize { selectedSize = product.sizes.first }
        }
    }
}

struct SizeGrid: View {
    let sizes: [String]
    @Binding var selection: String?

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 58), spacing: 10)], spacing: 10) {
            ForEach(sizes, id: \.self) { size in
                let isSelected = selection == size
                Button {
                    selection = size
                } label: {
                    Text(size)
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(isSelected ? .white : Theme.ink)
                        .background(isSelected ? Theme.crimson : Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(isSelected ? Theme.crimson : Theme.hairline, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Size \(size)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}
