//
//  CardTempatGelapPhaseTwo.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 12/06/26.
//

import SwiftUI

struct CardTempatGelapPhaseTwo: View {
    let items: [checklistTodo]
    @Binding var checkedItems: Set<UUID>

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                CardTempatGelapPhaseTwoCheckboxRow(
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
                        .padding(.leading, 80)
                }
            }
        }
        .cardDisplay()
    }
}

struct CardTempatGelapPhaseTwoCheckboxRow: View {
    let item: checklistTodo
    let isChecked: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            if let imageName = item.imageName {
                if imageName.contains(".") {
                    Image(systemName: imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 48, height: 48)
                        .foregroundColor(Color.BrandPrimaryGreen)
                } else {
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 48, height: 48)
                }
            } else {
                Image(systemName: "leaf.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .foregroundColor(Color.BrandPrimaryGreen)
            }

            VStack(alignment: .leading) {
                Text(item.title ?? "")
                    .font(.BodyLarge)
                    .fontWeight(.bold)
                    .foregroundColor(Color.NeutralPrimaryBlack)

                Text(item.desc)
                    .font(.BodyMedium)
                    .foregroundColor(Color.NeutralPrimaryBlack)
            }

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
    CardTempatGelapPhaseTwoCheckbox_Preview()
}

struct CardTempatGelapPhaseTwoCheckbox_Preview: View {
    @State private var checkedItems = Set<UUID>()
    var body: some View {
        CardTempatGelapPhaseTwo(
            items: Array(ChecklistData.persiapanBenih[8..<9]),
            checkedItems: $checkedItems
        )
        .padding()
    }
}
