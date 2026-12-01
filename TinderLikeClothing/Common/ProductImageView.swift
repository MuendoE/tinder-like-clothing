import SwiftUI

/// Shows a product photo, or illustrated artwork when the product has no photo
/// (or the photo can't load, e.g. offline).
struct ProductImageView: View {
    let product: Product
    var imageIndex: Int = 0

    var body: some View {
        if let url = imageURL {
            AsyncImage(url: url, transaction: Transaction(animation: .easeOut(duration: 0.2))) { phase in
                switch phase {
                case .success(let image):
                    ZStack {
                        Theme.surface
                        image
                            .resizable()
                            .scaledToFit()
                            .padding(12)
                    }
                case .failure:
                    ProductArtwork(product: product)
                default:
                    ZStack {
                        Theme.surface
                        ProgressView().tint(Theme.crimson)
                    }
                }
            }
        } else {
            ProductArtwork(product: product)
        }
    }

    private var imageURL: URL? {
        guard !product.imageURLs.isEmpty else { return nil }
        return product.imageURLs[min(max(imageIndex, 0), product.imageURLs.count - 1)]
    }
}

/// Flat illustration in the product's colour. Used for products without photos.
struct ProductArtwork: View {
    let product: Product

    var body: some View {
        let color = Color(hex: product.colorHex)
        GeometryReader { geometry in
            // Padding scales with the frame so the artwork reads at card size and thumbnail size alike.
            let inset = min(geometry.size.width, geometry.size.height) * 0.14
            ZStack {
                LinearGradient(
                    colors: [color.opacity(0.16), color.opacity(0.05)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                Group {
                    if product.category == .trousers {
                        ZStack {
                            TrousersShape().fill(color.gradient)
                            TrousersDetailShape().stroke(.white.opacity(0.35), style: StrokeStyle(lineWidth: max(inset * 0.04, 1), lineCap: .round))
                        }
                        .aspectRatio(0.58, contentMode: .fit)
                    } else {
                        Image(systemName: product.artworkSymbol ?? product.category.defaultArtworkSymbol)
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(color.gradient)
                    }
                }
                .padding(inset)
                .shadow(color: color.opacity(0.3), radius: inset * 0.3, y: inset * 0.2)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .accessibilityHidden(true)
    }
}

/// Simple trousers silhouette (SF Symbols has no trousers icon).
struct TrousersShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height, x = rect.minX, y = rect.minY
        var path = Path()
        path.move(to: CGPoint(x: x + 0.12 * w, y: y))
        path.addLine(to: CGPoint(x: x + 0.88 * w, y: y))
        path.addLine(to: CGPoint(x: x + 0.92 * w, y: y + 0.12 * h))
        path.addLine(to: CGPoint(x: x + 1.00 * w, y: y + 0.98 * h))
        path.addQuadCurve(to: CGPoint(x: x + 0.58 * w, y: y + 0.98 * h), control: CGPoint(x: x + 0.79 * w, y: y + 1.0 * h))
        path.addLine(to: CGPoint(x: x + 0.50 * w, y: y + 0.32 * h))
        path.addLine(to: CGPoint(x: x + 0.42 * w, y: y + 0.98 * h))
        path.addQuadCurve(to: CGPoint(x: x + 0.00 * w, y: y + 0.98 * h), control: CGPoint(x: x + 0.21 * w, y: y + 1.0 * h))
        path.addLine(to: CGPoint(x: x + 0.08 * w, y: y + 0.12 * h))
        path.closeSubpath()
        return path
    }
}

/// Waistband, fly and pocket seams drawn on top of `TrousersShape`.
struct TrousersDetailShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height, x = rect.minX, y = rect.minY
        var path = Path()
        path.move(to: CGPoint(x: x + 0.09 * w, y: y + 0.09 * h))
        path.addLine(to: CGPoint(x: x + 0.91 * w, y: y + 0.09 * h))
        path.move(to: CGPoint(x: x + 0.50 * w, y: y + 0.09 * h))
        path.addLine(to: CGPoint(x: x + 0.50 * w, y: y + 0.24 * h))
        path.move(to: CGPoint(x: x + 0.20 * w, y: y + 0.09 * h))
        path.addQuadCurve(to: CGPoint(x: x + 0.10 * w, y: y + 0.22 * h), control: CGPoint(x: x + 0.20 * w, y: y + 0.19 * h))
        path.move(to: CGPoint(x: x + 0.80 * w, y: y + 0.09 * h))
        path.addQuadCurve(to: CGPoint(x: x + 0.90 * w, y: y + 0.22 * h), control: CGPoint(x: x + 0.80 * w, y: y + 0.19 * h))
        return path
    }
}
