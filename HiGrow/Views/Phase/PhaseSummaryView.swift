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
                    summaryRow(label: "Total Task yang dikerjakan", value: "\(items.count) item")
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
                        checklistRow(item: item)

                        if index < items.count - 1 {
                            Divider()
                                .padding(.horizontal, 16)
                        }
                    }
                }
                .cardDisplay()
                .padding(.horizontal)

                Button("Tutup") {
                    onDismiss()
                }
                .primaryButton()
                .padding(.bottom, 8)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }

    private func summaryRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralDisabledText)

            Spacer()

            Text(value)
                .font(.BodyMediumSemibold)
                .foregroundColor(Color.NeutralPrimaryBlack)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func checklistRow(item: checklistTodo) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(Color.SuccessPrimaryGreen)
                .font(.system(size: 18))

            Text(item.desc)
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralPrimaryBlack)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    PhaseSummaryView(
        phase: .persiapanAlat,
        checkedItems: Set(ChecklistData.persiapanAlat.map { $0.id }),
        onDismiss: {}
    )
}
