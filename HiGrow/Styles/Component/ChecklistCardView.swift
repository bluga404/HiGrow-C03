//
//  ChecklistCardView.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct ChecklistItem: Identifiable {
    let id = UUID()
    let title: String
    var isChecked: Bool
}

struct ChecklistCardView: View {
    let title: String
    let items: [ChecklistItem]
    let onViewAll: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(title)
                    .font(.HeadingMedium)
                    .foregroundStyle(Color.NeutralPrimaryBlack)

                Spacer()

                Button {
                    onViewAll?()
                } label: {
                    Text("Lihat Semua")
                        .font(.BodyMedium)
                        .foregroundStyle(Color.BrandPrimaryGreen)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)

            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    ChecklistRow(item: item)

                    if index < items.count - 1 {
                        Divider()
                            .padding(.leading, 60)
                    }
                }
            }
            .background(Color.SurfacePrimaryWhite)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 24)
        }
    }
}

struct ChecklistRow: View {
    let item: ChecklistItem

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(item.isChecked ? Color.BrandPrimaryGreen : Color.NeutralDisabledBackground)
                .font(.system(size: 24))

            Text(item.title)
                .font(.BodyLarge)
                .foregroundStyle(Color.NeutralPrimaryBlack)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

#Preview {
    ChecklistCardView(
        title: "Checklist Fase Ini",
        items: [
            .init(title: "Media tanam", isChecked: true),
            .init(title: "Keranjang/baki", isChecked: true),
            .init(title: "Wadah air", isChecked: true),
            .init(title: "Pinset", isChecked: false),
            .init(title: "Benih kangkung", isChecked: false),
        ],
        onViewAll: nil
    )
}
