import SwiftUI

struct OnBoardingView: View {
    var onFinish: () -> Void
    @State private var currentPage = 0

    private let pages: [(image: ImageResource, title: String, description: String)] = [
        (.onboard1, "HiGrow", "Temani perjalanan kangkungmu dari benih sampai panen"),
        (.onboard2, "Dipandu Per Fase", "Checklist dan reminder membantu kamu merawat kangkung lebih teratur"),
        (.onboard3, "Kenapa Kratky?", "Cara termudah memulai hidroponik. Praktis dan minim perawatan"),
        (.onboard4, "Panen dalam 28 hari", "Mulai dengan kangkung, cepat tumbuh, mudah dirawat, dan bisa dipanen berulang")
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                    VStack(spacing: 0) {
                        Spacer()

                        Image(page.image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 300)

                        Spacer()

                        Text(page.title)
                            .foregroundStyle(Color.BrandPrimaryGreen)
                            .font(.DisplayLarge)

                        Text(page.description)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Color.NeutralDisabledText)
                            .font(.BodyLarge)
                            .padding(.horizontal, 16)
                            .padding(.top, 8)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: currentPage)

            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Circle()
                        .fill(index == currentPage ? Color.BrandPrimaryGreen : Color.NeutralDisabledBackground)
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.top, 24)
            .padding(.bottom, 16)

            Spacer()

            Button(currentPage < pages.count - 1 ? "Selanjutnya" : "Mulai Sekarang") {
                if currentPage < pages.count - 1 {
                    withAnimation {
                        currentPage += 1
                    }
                } else {
                    onFinish()
                }
            }
            .primaryButton()
        }
        .padding(16)
    }
}

#Preview {
    OnBoardingView(onFinish: {})
}
