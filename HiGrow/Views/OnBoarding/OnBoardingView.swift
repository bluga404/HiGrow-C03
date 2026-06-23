import SwiftUI

struct OnBoardingView: View {
    var onFinish: () -> Void
    @State private var currentPage = 0
    @State private var notificationRequested = false
    @State private var calendarRequested = false
    @State private var remindersRequested = false
    @State private var isRequestingPermission = false

    private var allPermissionsRequested: Bool {
        notificationRequested && calendarRequested && remindersRequested
    }
    
    private var visibleIndices: Range<Int> {
        allPermissionsRequested ? (0..<pages.count) : (0..<2)
    }

    private let pages: [(image: ImageResource, title: String, description: String)] = [
        (.onboard1, "HiGrow", "Temani perjalanan kangkungmu dari benih sampai panen"),
        (.onboard2, "Dipandu Per Fase", "Checklist dan reminder membantu kamu merawat kangkung lebih teratur"),
        (.onboard3, "Kenapa Kratky?", "Cara termudah memulai hidroponik. Praktis dan minim perawatan"),
        (.onboard4, "Panen dalam 28 hari", "Mulai dengan kangkung, cepat tumbuh, mudah dirawat, dan bisa dipanen berulang")
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(Array(visibleIndices), id: \.self) { index in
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
                        
                        if index == 1 {
                            VStack(spacing: 10) {
                                permissionButton(
                                    icon: "bell.fill",
                                    title: "Izinkan Notifikasi",
                                    requested: notificationRequested
                                ) {
                                    requestNotification()
                                }

                                if notificationRequested {
                                    permissionButton(
                                        icon: "calendar",
                                        title: "Izinkan Kalender",
                                        requested: calendarRequested
                                    ) {
                                        requestCalendar()
                                    }
                                }

                                if calendarRequested {
                                    permissionButton(
                                        icon: "checklist",
                                        title: "Izinkan Reminder",
                                        requested: remindersRequested
                                    ) {
                                        requestReminders()
                                    }
                                }
                            }
                            .padding(.top, 20)
                            .padding(.horizontal, 32)
                        }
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
            .primaryButton(isEnabled: currentPage != 1 || allPermissionsRequested)
        }
        .padding(16)
    }
    private func permissionButton(icon: String, title: String, requested: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: requested ? "checkmark.circle.fill" : icon)
                Text(requested ? "\(title) ✓" : title)
            }
            .frame(maxWidth: .infinity)
        }
        .primaryButton(isEnabled: !isRequestingPermission && !requested)
    }

    private func requestNotification() {
        isRequestingPermission = true
        NotificationManager.shared.requestAuthorization { _ in
            DispatchQueue.main.async {
                notificationRequested = true
                isRequestingPermission = false
            }
        }
    }

    private func requestCalendar() {
        isRequestingPermission = true
        CalendarManager.shared.requestCalendarAccess { _ in
            DispatchQueue.main.async {
                calendarRequested = true
                isRequestingPermission = false
            }
        }
    }

    private func requestReminders() {
        isRequestingPermission = true
        CalendarManager.shared.requestRemindersAccess { _ in
            DispatchQueue.main.async {
                remindersRequested = true
                isRequestingPermission = false
            }
        }
    }
}

#Preview {
    OnBoardingView(onFinish: {})
}
