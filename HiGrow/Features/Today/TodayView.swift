import SwiftUI

/// Today's tasks. Shows data from `GrowStore` and sends taps back to it.
struct TodayView: View {
    let store: GrowStore
    /// Called when a "Cek PPM" button is tapped.
    var onOpenPPM: () -> Void = {}
    @State private var saveFailed = false

    var body: some View {
        if let engine = store.engine {
            let list = TodayList(engine: engine)

            VStack(alignment: .leading, spacing: 16) {
                if list.isEmpty {
                    Text("Tidak ada tugas hari ini")
                        .font(.BodyMedium)
                        .foregroundColor(Color.NeutralDisabledText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .cardDisplay()
                }

                if !list.openSetup.isEmpty {
                    section(list.openSetup) { task in
                        card(task, isMissed: false) { toggle(task) }
                    }
                }

                if !list.today.isEmpty {
                    section(list.today) { task in
                        card(task, isMissed: false) { toggle(task) }
                    }
                }

                if !list.missed.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Terlewat kemarin")
                            .font(.CaptionLarge)
                            .foregroundColor(Color.NeutralDisabledText)
                        section(list.missed) { task in
                            card(task, isMissed: true) { toggle(task, day: list.missedDay) }
                        }
                    }
                }
            }
            .alert("Gagal menyimpan", isPresented: $saveFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Coba ketuk lagi.")
            }
        }
    }

    private func section(_ tasks: [PlanTask], @ViewBuilder row: @escaping (PlanTask) -> TaskCard) -> some View {
        TaskCardList(items: tasks) { task in
            row(task)
        }
    }

    private func card(_ task: PlanTask, isMissed: Bool, onTap: @escaping () -> Void) -> TaskCard {
        TaskCard(
            text: task.text,
            title: task.title,
            kind: task.kind,
            isDone: !isMissed && store.isDone(task.id),
            isMissed: isMissed,
            actionTitle: task.helper == .ppm ? "Cek PPM" : nil,
            onAction: task.helper == .ppm ? onOpenPPM : nil,
            onTap: onTap
        )
    }

    private func toggle(_ task: PlanTask, day: Int? = nil) {
        do {
            if day == nil && store.isDone(task.id) {
                try store.untick(task.id)
            } else {
                try store.tick(task.id, day: day)
            }
        } catch {
            saveFailed = true
        }
    }
}
