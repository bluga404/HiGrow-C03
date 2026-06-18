import SwiftUI

struct PhaseSummaryView: View {
    let phase: GrowPhase
    let checkedItems: Set<UUID>
    let onDismiss: () -> Void

    private var items: [checklistTodo] {
        phase.checklistItems
    }

    private var completedCount: Int {
        items.filter { checkedItems.contains($0.id) }.count
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 56))
                    .foregroundColor(Color.SuccessPrimaryGreen)
                    .padding(.top, 8)

                VStack(spacing: 4) {
                    Text(phase.displayName)
                        .font(.HeadingLarge)
                        .foregroundColor(Color.BrandPrimaryGreen)
                }

                Text("Fase ini sudah selesai kamu kerjakan!")
                    .font(.BodyMedium)
                    .foregroundColor(Color.NeutralDisabledText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 0) {
                    SummaryRow(label: "Total Task yang dikerjakan", value: "\(items.count) item")
                }
                .cardDisplay()
                .padding(.horizontal)
                
                HStack{
                    Text("Task yang dikerjakan")
                        .font(.BodyMediumSemibold)
                    Spacer()
                }.padding(.horizontal)
                

                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        ChecklistRow(item: item)

                        if index < items.count - 1 {
                            Divider()
                                .padding(.horizontal, 16)
                        }
                    }
                }
                .cardDisplay()
                .padding(.horizontal)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Close") {
                    onDismiss()
                }
            }
        }
    }

}

#Preview {
    PhaseSummaryView(
        phase: .persiapanAlat,
        checkedItems: Set(ChecklistData.persiapanAlat.map { $0.id }),
        onDismiss: {}
    )
}
