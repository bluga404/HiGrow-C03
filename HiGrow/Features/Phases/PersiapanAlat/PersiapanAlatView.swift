import SwiftUI

struct PersiapanAlatView: View {
    var onComplete: (() -> Void)?

    @PersistedSet("persiapanAlat_checkedItems") var checkedItems: Set<UUID> = []

    private var items: [checklistTodo] {
        GrowPhase.persiapanAlat.checklistItems
    }

    private var currentIds: Set<UUID> { Set(items.map { $0.id }) }
    private var isEnabled: Bool { items.allSatisfy { checkedItems.contains($0.id) } }

    private var progress: PhaseProgress {
        PhaseProgress(phase: .persiapanAlat, checkedItems: checkedItems.intersection(currentIds))
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 16) {
                Image(._0MascotHiGrowFasePersiapan)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 240)

                ProgressBarComponent(phaseProgress: progress)

                ChecklistCardList(items: items, checkedItems: $checkedItems, style: .icon(symbolColor: Color.blue))
                    .disabled(isEnabled)

                Spacer()

                if isEnabled {
                    Button("Selanjutnya") {
                        onComplete?()
                    }
                    .primaryButton()
                } else {
                    Button("Selanjutnya") { }
                        .primaryButton(isEnabled: false)
                }
            }.padding(.horizontal)
        }
        .onAppear {
            checkedItems = checkedItems.intersection(currentIds)
        }
    }
}

#Preview {
    PersiapanAlatView()
}
