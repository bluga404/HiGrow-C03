//
//  ChecklistComponent.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 07/06/26.
//

import SwiftUI

struct ChecklistComponent: View {
    @Binding var items: [ChecklistItem]
    let width: CGFloat
    let cornerRadius: CGFloat

    init(
        items: Binding<[ChecklistItem]>,
        width: CGFloat = 370,
        cornerRadius: CGFloat = 26
    ) {
        self._items = items
        self.width = width
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    ChecklistRowView(
                        item: item,
                        onToggle: {
                            items[index].isChecked.toggle()
                        }
                    )

                    if index < items.count - 1 {
                        Divider()
                            .overlay(Color.NeutralDisabledBackground.opacity(0.75))
                            .padding(.leading, item.imageName == nil ? 16 : 66)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(.ultraThinMaterial)
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.2), radius: 15, x: 5, y: 10)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
        }
        .frame(width: width, alignment: .topLeading)
        .fixedSize(horizontal: false, vertical: true)
        
    }
}

private struct ChecklistRowView: View {
    let item: ChecklistItem
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            if let imageName = item.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 42, height: 42)
                    .padding(4)
                    .background(Color.white.opacity(0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.BodyMedium.weight(.medium))
                    .foregroundStyle(Color.SurfacePrimaryBlack)
                    .fixedSize(horizontal: false, vertical: true)

                Text(item.description)
                    .font(.CaptionLarge)
                    .foregroundStyle(Color.NeutralDisabledText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            Button(action: onToggle) {
                Image(systemName: item.isChecked ? "checkmark" : "")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.BrandPrimaryGreen)
                    .frame(width: 22, height: 22)
                    .background(Color.white.opacity(0.95))
                    .overlay(
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .stroke(Color.BrandPrimaryGreen, lineWidth: 2)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 12)
    }
}

#Preview {
    @Previewable @State var items = [
        ChecklistItem(title: "Benih Kangkung", description: "desc", isChecked: true),
        ChecklistItem(imageName: "Bitmap", title: "Media Tanam", description: "desc", isChecked: true),
        ChecklistItem(title: "Keranjang", description: "desc", isChecked: true),
        ChecklistItem(imageName: "Bitmap", title: "Wadah Air", description: "desc", isChecked: true),
        ChecklistItem(title: "Pinset", description: "desc", isChecked: true),
        ChecklistItem(imageName: "Bitmap", title: "Air Bersih", description: "desc", isChecked: true)
    ]

    ChecklistComponent(items: $items)
}
