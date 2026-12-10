import SwiftUI

struct OnBoardingView: View {
    var onFinish: () -> Void
    @State private var currentPage = 0

    private let pages: [(image: ImageResource, title: String, description: String)] = [
        (.onboard3, "Apa itu Kratky?", "Kratky adalah cara menanam hidroponik tanpa pompa. Akar tanaman menyerap nutrisi dari air di dalam wadah."),
        (.onboard4, "Panen dalam 28 hari", "Ikuti perjalanan kangkungmu dari benih hingga siap panen dalam 28 hari."),
        (.onboard2, "Dipandu setiap hari", "HiGrow menunjukkan langkah yang perlu kamu lakukan setiap hari, dari menyiapkan alat hingga panen.")
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(pages.indices, id: \.self) { index in
                    let page = pages[index]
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

            Button(currentPage < pages.count - 1 ? "Selanjutnya" : "Mulai Tanam") {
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
