import SwiftUI

/// An instruction for the top card, triggered by the buttons under the deck.
enum CardCommand: Equatable {
    case pass
    case want
    case bag(size: String)
}

/// Up to three cards stacked on top of each other. The first card is on top and is the only one you can swipe.
struct CardStack: View {
    let cards: [Product]
    @Binding var command: CardCommand?
    let onSwipeStarted: () -> Void
    let onSwiped: (Product, CardCommand) -> Void
    let onShowDetails: (Product) -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(Array(cards.enumerated()).reversed(), id: \.element.id) { index, product in
                    SwipeableCardView(
                        product: product,
                        isTop: index == 0,
                        cardWidth: geometry.size.width,
                        command: index == 0 ? $command : .constant(nil),
                        onSwipeStarted: onSwipeStarted,
                        onSwiped: onSwiped,
                        onShowDetails: onShowDetails
                    )
                    .scaleEffect(1 - CGFloat(index) * 0.04, anchor: .bottom)
                    .offset(y: CGFloat(index) * 10)
                    .zIndex(Double(cards.count - index))
                    .transition(.asymmetric(insertion: .scale(scale: 0.9).combined(with: .opacity), removal: .identity))
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: cards.map(\.id))
        }
    }
}

/// Drag-to-swipe behaviour (adapted from the original project's SwipeableCardView).
/// Right = want (wishlist), left = pass, bag button = flies up into the bag.
struct SwipeableCardView: View {
    let product: Product
    let isTop: Bool
    let cardWidth: CGFloat
    @Binding var command: CardCommand?
    /// Called as soon as the card starts flying away, so the screen can block input until it's gone.
    let onSwipeStarted: () -> Void
    let onSwiped: (Product, CardCommand) -> Void
    let onShowDetails: (Product) -> Void

    @State private var offset: CGSize = .zero
    @State private var isLeaving = false
    @State private var isBagging = false

    private var threshold: CGFloat { max(cardWidth * 0.32, 80) }

    var body: some View {
        ProductCardView(product: product, isInteractive: isTop) {
            onShowDetails(product)
        }
        .overlay(alignment: .topLeading) {
            StampView(text: "WANT", color: Theme.crimson, angle: -14)
                .opacity(wantProgress)
                .padding(26)
        }
        .overlay(alignment: .topTrailing) {
            StampView(text: "PASS", color: Theme.ink, angle: 14)
                .opacity(passProgress)
                .padding(26)
        }
        .overlay(alignment: .top) {
            StampView(text: "IN THE BAG", color: Theme.crimson, angle: 0)
                .opacity(isBagging ? 1 : 0)
                .padding(.top, 26)
        }
        .offset(offset)
        .rotationEffect(.degrees(Double(offset.width) / 22), anchor: .bottom)
        .simultaneousGesture(dragGesture, including: isTop && !isLeaving ? .all : .subviews)
        .allowsHitTesting(isTop)
        .onChange(of: command) { _, newValue in
            guard isTop, let newValue else { return }
            command = nil
            flyAway(newValue)
        }
        .accessibilityElement(children: .contain)
        .accessibilityActions {
            if isTop {
                Button("Want") { flyAway(.want) }
                Button("Pass") { flyAway(.pass) }
            }
        }
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard !isLeaving else { return }
                offset = value.translation
            }
            .onEnded { value in
                guard !isLeaving else { return }
                let dx = value.translation.width
                let predicted = value.predictedEndTranslation.width
                if dx > threshold || predicted > cardWidth {
                    flyAway(.want)
                } else if dx < -threshold || predicted < -cardWidth {
                    flyAway(.pass)
                } else {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { offset = .zero }
                }
            }
    }

    private func flyAway(_ command: CardCommand) {
        guard !isLeaving else { return }
        isLeaving = true
        onSwipeStarted()
        let target: CGSize
        switch command {
        case .want:
            target = CGSize(width: cardWidth * 1.6, height: offset.height + 60)
        case .pass:
            target = CGSize(width: -cardWidth * 1.6, height: offset.height + 60)
        case .bag:
            isBagging = true
            target = CGSize(width: 0, height: -cardWidth * 2.6)
        }
        withAnimation(.easeIn(duration: command == .pass || command == .want ? 0.28 : 0.4)) {
            offset = target
        } completion: {
            onSwiped(product, command)
        }
    }

    private var wantProgress: Double {
        isBagging ? 0 : min(max(Double(offset.width / threshold), 0), 1)
    }

    private var passProgress: Double {
        isBagging ? 0 : min(max(Double(-offset.width / threshold), 0), 1)
    }
}

/// The card itself: photo area (tap left/right to flip through photos) and an info panel.
struct ProductCardView: View {
    let product: Product
    var isInteractive = true
    var onShowDetails: () -> Void = {}

    @State private var imageIndex = 0

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geometry in
                ProductImageView(product: product, imageIndex: imageIndex)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .contentShape(Rectangle())
                    .onTapGesture(coordinateSpace: .local) { location in
                        guard isInteractive, product.imageURLs.count > 1 else { return }
                        if location.x < geometry.size.width / 2 {
                            imageIndex = max(imageIndex - 1, 0)
                        } else {
                            imageIndex = min(imageIndex + 1, product.imageURLs.count - 1)
                        }
                    }
            }
            .overlay(alignment: .top) { pageIndicator }
            .overlay(alignment: .bottomLeading) {
                Text("\(product.department.title) · \(product.category.title)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.white.opacity(0.92), in: Capsule())
                    .padding(12)
            }

            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(product.brand.uppercased())
                        .font(.caption.weight(.semibold))
                        .tracking(1.2)
                        .foregroundStyle(Theme.muted)
                    Text(product.name)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                    Text(product.formattedPrice)
                        .font(.headline)
                        .foregroundStyle(Theme.crimson)
                }
                Spacer(minLength: 0)
                Button(action: onShowDetails) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(Theme.crimson)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Details for \(product.name)")
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(Color.white)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Theme.hairline, lineWidth: 1))
        .shadow(color: .black.opacity(0.10), radius: 16, y: 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(product.brand) \(product.name), \(product.formattedPrice)")
    }

    @ViewBuilder
    private var pageIndicator: some View {
        if product.imageURLs.count > 1 {
            HStack(spacing: 4) {
                ForEach(product.imageURLs.indices, id: \.self) { index in
                    Capsule()
                        .fill(index == imageIndex ? Theme.crimson : Theme.ink.opacity(0.15))
                        .frame(height: 3)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
        }
    }
}

struct StampView: View {
    let text: String
    let color: Color
    let angle: Double

    var body: some View {
        Text(text)
            .font(.system(size: 30, weight: .heavy, design: .rounded))
            .tracking(2)
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(color, lineWidth: 4))
            .rotationEffect(.degrees(angle))
            .accessibilityHidden(true)
    }
}
