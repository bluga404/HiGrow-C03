import SwiftUI

/// "Siapkan Alat" (D9): a shopping list. Shows data from `GrowStore`, sends the answers back to it.
struct ShoppingListView: View {
    let store: GrowStore
    var onComplete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var saveFailed = false

    private var tools: [ToolInfo] { ToolCatalog.tools }
    private var ownedCount: Int { tools.filter { store.toolChoice($0.id) == .punya }.count }
    private var isComplete: Bool { store.ownsAllTools(ToolCatalog.ids) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header

                    ForEach(tools) { tool in
                        if let task = store.plan.tasks.first(where: { $0.id == tool.id }) {
                            ToolRow(
                                tool: tool,
                                title: task.title ?? "",
                                text: task.text,
                                choice: store.toolChoice(tool.id),
                                onChoose: { owned in choose(tool.id, owned: owned) }
                            )
                        }
                    }
                }
                .padding(16)
            }

            Button("Selanjutnya") {
                onComplete()
                dismiss()
            }
            .primaryButton(isEnabled: isComplete)
            .disabled(!isComplete)
            .padding(16)
        }
        .background(Color.SurfacePrimaryWhite.ignoresSafeArea())
        .alert("Gagal menyimpan", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Coba ketuk lagi.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Siapkan Alat")
                .font(.DisplayLarge)
                .foregroundColor(Color.BrandPrimaryGreen)

            Text("Pilih Punya atau Perlu beli untuk setiap alat. Lanjut kalau semuanya sudah Punya.")
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralDisabledText)

            Text("\(ownedCount) dari \(tools.count) alat sudah Punya")
                .font(.BodySmall)
                .foregroundColor(Color.BrandPrimaryGreen)
        }
    }

    private func choose(_ toolID: String, owned: Bool) {
        do {
            try store.setTool(toolID, owned: owned)
        } catch {
            saveFailed = true
        }
    }
}

/// One tool: photo, one line on what it does, the two choices and, when it needs buying, shop links.
private struct ToolRow: View {
    let tool: ToolInfo
    let title: String
    let text: String
    let choice: ToolChoice?
    let onChoose: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 16) {
                photo
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.BodyLarge)
                        .fontWeight(.bold)
                        .foregroundColor(Color.NeutralPrimaryBlack)
                    Text(text)
                        .font(.BodyMedium)
                        .foregroundColor(Color.NeutralPrimaryBlack)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 8) {
                choiceButton("Punya", isSelected: choice == .punya, selectedColor: Color.BrandPrimaryGreen, selectedText: Color.SurfacePrimaryWhite) {
                    onChoose(true)
                }
                choiceButton("Perlu beli", isSelected: choice == .perluBeli, selectedColor: Color.WarningPrimaryYellow, selectedText: Color.NeutralPrimaryBlack) {
                    onChoose(false)
                }
            }

            if choice == .perluBeli, let query = tool.shopQuery {
                HStack(spacing: 8) {
                    ForEach(ShopSearch.Shop.allCases, id: \.self) { shop in
                        if let url = ShopSearch.url(for: query, in: shop) {
                            Link(destination: url) {
                                Label("Cari di \(shop.name)", systemImage: "magnifyingglass")
                                    .font(.BodySmall)
                                    .foregroundColor(Color.InfoPrimaryBlue)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(Color.InfoSurfaceBlue)
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardDisplay()
    }

    @ViewBuilder
    private var photo: some View {
        if tool.imageName.contains(".") {
            Image(systemName: tool.imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
                .foregroundColor(Color.InfoPrimaryBlue)
        } else {
            Image(tool.imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
        }
    }

    private func choiceButton(_ label: String, isSelected: Bool, selectedColor: Color, selectedText: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.BodyMediumSemibold)
                .foregroundColor(isSelected ? selectedText : Color.NeutralPrimaryBlack)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isSelected ? selectedColor : Color.NeutralDisabledBackground)
                .cornerRadius(10)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
