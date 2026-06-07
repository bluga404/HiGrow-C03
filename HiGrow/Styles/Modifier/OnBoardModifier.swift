//
//  OnBoardModifier.swift
//  HiGrow
//
//  Created by Jon on 07/06/26.
//

import SwiftUI

struct OnBoardingContentModifier: ViewModifier {
    let image: String
    let title: String
    let subtitle: String

    func body(content: Content) -> some View {
        VStack {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 300)

            Text(title)
                .font(.DisplayLarge)
                .foregroundStyle(Color.BrandPrimaryGreen)
                .padding(16)

            Text(subtitle)
                .font(.BodyLarge)
                .foregroundStyle(Color.NeutralPrimaryBlack)
                .multilineTextAlignment(.center)
        }
    }
}

extension View {
    func onBoardingContent(image: String, title: String, subtitle: String) -> some View {
        modifier(OnBoardingContentModifier(image: image, title: title, subtitle: subtitle))
    }
}
