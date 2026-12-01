import SwiftUI

/// Past orders, newest first.
struct OrdersView: View {
    @Environment(ShopStore.self) private var store
    @Environment(AppRouter.self) private var router

    var body: some View {
        NavigationStack {
            Group {
                if store.orders.isEmpty {
                    EmptyStateView(
                        systemImage: "shippingbox",
                        title: "No orders yet",
                        message: "When you check out, your orders will show up here."
                    ) {
                        Button("Start swiping") { router.tab = .discover }
                            .buttonStyle(PrimaryButtonStyle())
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(store.orders) { order in
                        NavigationLink {
                            OrderDetailView(order: order)
                        } label: {
                            OrderRow(order: order)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .background(Theme.background)
            .navigationTitle("Orders")
        }
    }
}

struct OrderRow: View {
    let order: Order

    var body: some View {
        HStack(spacing: 14) {
            if let first = order.lines.first {
                ProductImageView(product: first.product)
                    .frame(width: 56, height: 70)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(order.id)
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                Text(order.placedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
                Text("\(order.itemCount) \(order.itemCount == 1 ? "item" : "items") · Processing")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.crimson)
            }
            Spacer()
            Text(Money.format(order.pricing.totalCents))
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Theme.ink)
        }
        .padding(.vertical, 4)
    }
}

struct OrderDetailView: View {
    let order: Order

    var body: some View {
        List {
            Section("Items") {
                ForEach(order.lines) { line in
                    HStack(spacing: 12) {
                        ProductImageView(product: line.product)
                            .frame(width: 48, height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(line.product.name)
                                .font(.subheadline.weight(.semibold))
                            Text(line.product.isOneSize ? "Qty \(line.quantity)" : "Size \(line.size) · Qty \(line.quantity)")
                                .font(.caption)
                                .foregroundStyle(Theme.muted)
                        }
                        Spacer()
                        Text(Money.format(line.lineTotalCents))
                            .font(.subheadline)
                    }
                }
            }

            Section("Delivering to") {
                Text(order.shipTo.formatted)
                    .font(.subheadline)
                Text(order.email)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
            }

            Section("Delivery & payment") {
                SummaryRow(title: order.delivery.title, value: order.delivery.estimate)
                SummaryRow(title: order.payment.title, value: order.paymentReference)
            }

            Section("Summary") {
                SummaryRow(title: "Subtotal", value: Money.format(order.pricing.subtotalCents))
                SummaryRow(title: "Delivery", value: order.pricing.deliveryCents == 0 ? "Free" : Money.format(order.pricing.deliveryCents))
                HStack {
                    Text("Total").fontWeight(.bold)
                    Spacer()
                    Text(Money.format(order.pricing.totalCents))
                        .fontWeight(.bold)
                        .foregroundStyle(Theme.crimson)
                }
            }
        }
        .navigationTitle(order.id)
        .navigationBarTitleDisplayMode(.inline)
    }
}
