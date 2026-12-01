import SwiftUI

/// Department switch (All / Men / Women) plus scrollable category chips.
struct FilterBar: View {
    @Binding var filter: ProductFilter
    @Namespace private var selectionNamespace

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 4) {
                ForEach(DepartmentFilter.allCases) { department in
                    let isSelected = filter.department == department
                    Button {
                        withAnimation(.snappy(duration: 0.25)) { filter.department = department }
                    } label: {
                        Text(department.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(isSelected ? .white : Theme.ink)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background {
                                if isSelected {
                                    Capsule()
                                        .fill(Theme.crimson)
                                        .matchedGeometryEffect(id: "department", in: selectionNamespace)
                                }
                            }
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(4)
            .background(Theme.surface, in: Capsule())
            .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All", isSelected: filter.category == nil) {
                        withAnimation(.snappy) { filter.category = nil }
                    }
                    ForEach(ProductCategory.allCases) { category in
                        FilterChip(title: category.title, isSelected: filter.category == category) {
                            withAnimation(.snappy) {
                                filter.category = filter.category == category ? nil : category
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 2)
            }
        }
        .padding(.top, 4)
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(isSelected ? .semibold : .medium))
                .foregroundStyle(isSelected ? Theme.crimson : Theme.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? Theme.crimsonTint : Color.white, in: Capsule())
                .overlay(Capsule().stroke(isSelected ? Theme.crimson : Theme.hairline, lineWidth: isSelected ? 1.5 : 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var filter = ProductFilter(department: .men, category: .trousers)
    FilterBar(filter: $filter)
}
