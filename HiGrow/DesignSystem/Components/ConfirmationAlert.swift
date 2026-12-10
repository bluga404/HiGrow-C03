//
//  ConfirmationAlert.swift
//  HiGrow
//
//  Created by Jon on 15/06/26.
//

import SwiftUI

struct ConfirmationAlert: View {
    let title: String
    let message: String
    let acceptText: String
    let declineText: String
    let onAccept: () -> Void
    let onDecline: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { onDecline() }

            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(title)
                        .font(.BodyLargeBold)
                        .foregroundColor(Color.NeutralPrimaryBlack)

                    Text(message)
                        .font(.BodyMedium)
                        .foregroundColor(Color.NeutralPrimaryBlack)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 12) {
                    Button(declineText) { onDecline() }
                        .declineButton()

                    Button(acceptText) { onAccept() }
                        .acceptButton()
                }
            }
            .padding(24)
            .background(Color(hex: "#F5F5F5"))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 32)
        }
    }
}

#Preview {
    ConfirmationAlert(
        title: "Benih siap disimpan?",
        message: "Pastikan benih sudah masuk ke rockwool yang lembap, lalu simpan di tempat gelap tanpa cahaya",
        acceptText: "Mulai timer",
        declineText: "Cek lagi",
        onAccept: {},
        onDecline: {}
    )
}
