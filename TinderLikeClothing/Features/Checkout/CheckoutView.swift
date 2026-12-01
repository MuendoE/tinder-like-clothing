import SwiftUI

/// Delivery details, delivery speed, payment method and order summary.
struct CheckoutView: View {
    let onOrderPlaced: (Order) -> Void

    @Environment(ShopStore.self) private var store
    @State private var isPlacing = false
    @State private var errorMessage: String?
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case name, email, phone, address, city, postcode, country
    }

    var body: some View {
        @Bindable var store = store
        let form = store.checkoutForm
        let pricing = store.pricing(for: form.delivery)

        Form {
            Section {
                TextField("Full name", text: $store.checkoutForm.fullName)
                    .textContentType(.name)
                    .focused($focusedField, equals: .name)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .email }
                TextField("Email", text: $store.checkoutForm.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focusedField, equals: .email)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .phone }
                TextField("Phone (optional)", text: $store.checkoutForm.phone)
                    .textContentType(.telephoneNumber)
                    .keyboardType(.phonePad)
                    .focused($focusedField, equals: .phone)
            } header: {
                HStack {
                    Text("Contact")
                    Spacer()
                    DemoBadge().textCase(nil)
                }
            }

            Section("Delivery address") {
                TextField("Address", text: $store.checkoutForm.addressLine)
                    .textContentType(.fullStreetAddress)
                    .focused($focusedField, equals: .address)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .city }
                TextField("City", text: $store.checkoutForm.city)
                    .textContentType(.addressCity)
                    .focused($focusedField, equals: .city)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .postcode }
                TextField("Postcode", text: $store.checkoutForm.postcode)
                    .textContentType(.postalCode)
                    .textInputAutocapitalization(.characters)
                    .focused($focusedField, equals: .postcode)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .country }
                TextField("Country", text: $store.checkoutForm.country)
                    .textContentType(.countryName)
                    .focused($focusedField, equals: .country)
                    .submitLabel(.done)
            }

            Section("Delivery") {
                Picker("Delivery", selection: $store.checkoutForm.delivery) {
                    ForEach(DeliveryOption.allCases) { option in
                        let cost = option.costCents(forSubtotal: pricing.subtotalCents)
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(option.title)
                                Text(option.estimate)
                                    .font(.caption)
                                    .foregroundStyle(Theme.muted)
                            }
                            Spacer()
                            Text(cost == 0 ? "Free" : Money.format(cost))
                                .fontWeight(.semibold)
                        }
                        .tag(option)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }

            Section {
                Picker("Payment", selection: $store.checkoutForm.payment) {
                    ForEach(PaymentMethod.allCases) { method in
                        Label(method.title, systemImage: method.symbolName)
                            .tag(method)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } header: {
                Text("Payment")
            } footer: {
                Text("Demo mode: no payment is taken and no card details are collected. Connect a payment provider such as Stripe before going live.")
            }

            Section("Order summary") {
                ForEach(store.bagLines) { line in
                    HStack(alignment: .firstTextBaseline) {
                        Text("\(line.item.quantity) × \(line.product.name)")
                            .lineLimit(1)
                        if !line.product.isOneSize {
                            Text(line.item.size)
                                .foregroundStyle(Theme.muted)
                        }
                        Spacer()
                        Text(Money.format(line.lineTotalCents))
                    }
                    .font(.subheadline)
                }
                SummaryRow(title: "Subtotal", value: Money.format(pricing.subtotalCents))
                SummaryRow(title: "Delivery", value: pricing.deliveryCents == 0 ? "Free" : Money.format(pricing.deliveryCents))
                HStack {
                    Text("Total").fontWeight(.bold)
                    Spacer()
                    Text(Money.format(pricing.totalCents))
                        .fontWeight(.bold)
                        .foregroundStyle(Theme.crimson)
                }
            }
        }
        .disabled(isPlacing)
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(isPlacing)
        .toolbar(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                if let hint = validationHint(for: form) {
                    Text(hint)
                        .font(.caption)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                }
                Button {
                    focusedField = nil
                    Task { await placeOrder() }
                } label: {
                    if isPlacing {
                        ProgressView().tint(.white)
                    } else {
                        Text("Place order · \(Money.format(pricing.totalCents))")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!form.isValid || isPlacing || store.bagLines.isEmpty)
            }
            .padding(16)
            .background(.white)
            .overlay(alignment: .top) { Divider() }
        }
        .alert("Couldn't place your order", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private func validationHint(for form: CheckoutForm) -> String? {
        if !form.missingFields.isEmpty {
            return "Still needed: \(form.missingFields.joined(separator: ", "))"
        }
        if !form.isEmailValid {
            return "Please check your email address."
        }
        return nil
    }

    private func placeOrder() async {
        isPlacing = true
        defer { isPlacing = false }
        do {
            let order = try await store.placeOrder()
            onOrderPlaced(order)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct SummaryRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title).foregroundStyle(Theme.muted)
            Spacer()
            Text(value)
        }
        .font(.subheadline)
    }
}
