//
//  CardRendamPhaseOne.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 12/06/26.
//

import SwiftUI

struct CardRendamPhaseOne: View {
    let items: [checklistTodo]
    @Binding var checkedItems: Set<UUID>

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                CardRendamPhaseOneRow(
                    item: item,
                    isChecked: checkedItems.contains(item.id)
                ) {
                    if checkedItems.contains(item.id) {
                        checkedItems.remove(item.id)
                    } else {
                        checkedItems.insert(item.id)
                    }
                }

                if index < items.count - 1 {
                    Divider()
                        .background(Color.gray.opacity(0.2))
                        .padding(.leading, 16)
                }
            }
        }
        .cardDisplay()
    }
}

struct CardRendamPhaseOneRow: View {
    let item: checklistTodo
    let isChecked: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            Text(item.desc)
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralPrimaryBlack)

            Spacer()

            Button(action: onToggle) {
                Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundColor(isChecked ? Color.BrandPrimaryGreen : Color.gray.opacity(0.4))
            }
            .buttonStyle(CheckboxButtonStyle(isChecked: isChecked))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .onTapGesture { onToggle() }
    }
}

#Preview {
    CardRendamPhaseOne_Preview()
}

struct CardRendamPhaseOne_Preview: View {
    @State private var checkedItems = Set<UUID>()
    var body: some View {
        CardRendamPhaseOne(
            items: Array(ChecklistData.persiapanBenih[0...2]),
            checkedItems: $checkedItems
        )
        .padding()
    }
}
