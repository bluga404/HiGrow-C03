import SwiftUI

struct PersiapanAlatView: View {
    var onComplete: (() -> Void)?

    @PersistedSet("persiapanAlat_checkedItems") var checkedItems: Set<UUID> = []
    private var isEnabled: Bool { checkedItems.count == items.count }

    private var progress: PhaseProgress {
        PhaseProgress(phase: .persiapanAlat, checkedItems: checkedItems)
    }

    private var items: [checklistTodo] {
        GrowPhase.persiapanAlat.checklistItems
    }

    var body: some View {
        ScrollView{
            VStack(spacing: 16) {
                Image(._0MascotHiGrowFasePersiapan)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 240)

                ProgressBarComponent(phaseProgress: progress)

                CardDisplayAlatBahan(items: items, checkedItems: $checkedItems)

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
    }
}

#Preview {
    PersiapanAlatView()
}
