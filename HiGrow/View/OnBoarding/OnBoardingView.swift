//
//  OnBoardingView.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct OnBoardingView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentPage = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button("Lewati") {
                    // TODO: navigate to main
                }
                .font(.BodyMedium)
                .foregroundStyle(Color.NeutralPrimaryBlack)
                .animation(.easeInOut, value: currentPage)
            }

            Spacer()

            ZStack {
                // Page 1
                EmptyView()
                    .onBoardingContent(image: "OnBoard1", title: "HiGrow", subtitle: "Temani perjalanan kangkungmu dari benih sampai panen")
                    .opacity(currentPage == 0 ? 1 : 0)

                // Page 2
                EmptyView()
                    .onBoardingContent(image: "OnBoard2", title: "Dipandu Per Fase", subtitle: "Checklist dan reminder membantu kamu merawat kangkung lebih teratur")
                    .opacity(currentPage == 1 ? 1 : 0)
            }
            .animation(.easeInOut(duration: 0.4), value: currentPage)

            HStack(spacing: 8) {
                Circle()
                    .fill(currentPage == 0 ? Color.BrandPrimaryGreen : Color.NeutralDisabledBackground)
                    .frame(width: 8, height: 8)
                Circle()
                    .fill(currentPage == 1 ? Color.BrandPrimaryGreen : Color.NeutralDisabledBackground)
                    .frame(width: 8, height: 8)
            }
            .padding(16)

            Spacer()

            Button(currentPage == 0 ? "Selanjutnya" : "Mulai Sekarang") {
                if currentPage == 0 {
                    withAnimation {
                        currentPage = 1
                    }
                } else {
                    // TODO: navigate to main
                }
            }
            .primaryButton()
        }
        .padding(16)
    }


}

#Preview {
    OnBoardingView()
}
