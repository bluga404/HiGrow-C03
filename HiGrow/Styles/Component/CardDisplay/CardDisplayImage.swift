//
//  CardDisplayImage.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 12/06/26.
//

import SwiftUI

struct CardDisplayImage: View {
    let items: [checklistTodo]
    @Binding var checkedItems: Set<UUID>

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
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

                    Text(item.desc)
                        .font(.BodyMedium)
                        .foregroundColor(Color.NeutralPrimaryBlack)

                    Spacer()

                    Button(action: {
                        if checkedItems.contains(item.id) {
                            checkedItems.remove(item.id)
                        } else {
                            checkedItems.insert(item.id)
                        }
                    }) {
                        Image(systemName: checkedItems.contains(item.id) ? "checkmark.square.fill" : "square")
                            .resizable()
                            .frame(width: 24, height: 24)
                            .foregroundColor(checkedItems.contains(item.id) ? Color.BrandPrimaryGreen : Color.gray.opacity(0.4))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)

                if index < items.count - 1 {
                    Divider()
                        .background(Color.gray.opacity(0.2))
                        .padding(.leading, 80)
                }
            }
        }
        .background(Color.SurfacePrimaryWhite)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    CardDisplayImagePreview()
}

struct CardDisplayImagePreview: View {
    @State private var checkedItems = Set<UUID>()
    var body: some View {
        CardDisplayImage(
            items: ChecklistData.persiapanBenih,
            checkedItems: $checkedItems
        )
        .padding()
    }
}
