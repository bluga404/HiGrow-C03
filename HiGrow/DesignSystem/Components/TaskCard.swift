import SwiftUI

/// The four looks of a task row.
enum TaskCardState: Equatable {
    case normal
    case done
    /// A setup task that is still open. Shown strong.
    case wajib
    /// A daily task that was missed yesterday.
    case terlewat

    init(kind: PlanTaskKind, isDone: Bool, isMissed: Bool) {
        if isDone {
            self = .done
        } else if kind == .setup {
            self = .wajib
        } else if isMissed {
            self = .terlewat
        } else {
            self = .normal
        }
    }
}

/// One task row. It only shows what it is given and sends a tap. No logic.
/// Wrap rows in a `TaskCardList` to get the card background and dividers.
struct TaskCard: View {
    enum Layout: Equatable {
        /// Text and checkbox.
        case text
        /// Icon, title, text and checkbox. `imageName` is an asset, or an SF Symbol when it has a ".".
        case icon(symbolColor: Color)
    }

    let text: String
    var title: String?
    var imageName: String?
    var layout: Layout = .text
    let kind: PlanTaskKind
    let isDone: Bool
    var isMissed: Bool = false
    /// Optional second button under the text, for example "Cek PPM".
    var actionTitle: String?
    var onAction: (() -> Void)?
    let onTap: () -> Void

    private var state: TaskCardState {
        TaskCardState(kind: kind, isDone: isDone, isMissed: isMissed)
    }

    var body: some View {
        HStack(spacing: 16) {
            if case .icon(let symbolColor) = layout {
                icon(symbolColor: symbolColor)
            }

            VStack(alignment: .leading) {
                badge

                if case .icon = layout {
                    Text(title ?? "")
                        .font(.BodyLarge)
                        .fontWeight(.bold)
                        .foregroundColor(Color.NeutralPrimaryBlack)
                }

                Text(text)
                    .font(.BodyMedium)
                    .fontWeight(state == .wajib ? .semibold : nil)
                    .foregroundColor(Color.NeutralPrimaryBlack)

                if let actionTitle, let onAction {
                    Button(action: onAction) {
                        Text(actionTitle)
                            .font(.BodyMediumSemibold)
                            .foregroundColor(Color.BrandPrimaryGreen)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.BrandSecondaryGreen)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
            }

            Spacer()

            Button(action: onTap) {
                Image(systemName: isDone ? "checkmark.square.fill" : "square")
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundColor(isDone ? Color.BrandPrimaryGreen : Color.gray.opacity(0.4))
            }
            .buttonStyle(CheckboxButtonStyle(isChecked: isDone))
            .accessibilityLabel(isDone ? "Sudah dikerjakan" : "Belum dikerjakan")
            .accessibilityHint("Ketuk untuk mengubah")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(state == .wajib ? Color.BrandSecondaryGreen.opacity(0.5) : Color.clear)
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    }

    @ViewBuilder
    private var badge: some View {
        switch state {
        case .wajib:
            Text("Wajib")
                .font(.CaptionMedium)
                .fontWeight(.bold)
                .foregroundColor(Color.BrandPrimaryGreen)
        case .terlewat:
            Text("Terlewat")
                .font(.CaptionMedium)
                .fontWeight(.bold)
                .foregroundColor(Color.NeutralPrimaryBlack)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Color.WarningSurfaceYellow)
                .clipShape(Capsule())
        case .normal, .done:
            EmptyView()
        }
    }

    @ViewBuilder
    private func icon(symbolColor: Color) -> some View {
        if let imageName {
            if imageName.contains(".") {
                Image(systemName: imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .foregroundColor(symbolColor)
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
    }
}

/// The white card with dividers that holds a list of `TaskCard` rows.
struct TaskCardList<Item: Identifiable, Row: View>: View {
    let items: [Item]
    var dividerInset: CGFloat = 16
    @ViewBuilder let row: (Item) -> Row

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                row(item)

                if index < items.count - 1 {
                    Divider()
                        .background(Color.gray.opacity(0.2))
                        .padding(.leading, dividerInset)
                }
            }
        }
        .cardDisplay()
    }
}

#Preview("Normal") {
    TaskCard(text: "Perhatikan ketersediaan air", kind: .daily, isDone: false, onTap: {})
        .cardDisplay()
        .padding()
}

#Preview("Done") {
    TaskCard(text: "Perhatikan ketersediaan air", kind: .daily, isDone: true, onTap: {})
        .cardDisplay()
        .padding()
}

#Preview("Wajib") {
    TaskCard(text: "Ganti air yang ada di wadah plastik dengan air nutrisi tersebut", kind: .setup, isDone: false, onTap: {})
        .cardDisplay()
        .padding()
}

#Preview("Terlewat") {
    TaskCard(text: "Perhatikan ketersediaan air", kind: .daily, isDone: false, isMissed: true, onTap: {})
        .cardDisplay()
        .padding()
}

#Preview("Icon layout") {
    TaskCard(text: "Untuk mengukur kadar nutrisi di dalam air", title: "TDS Meter", imageName: "TDSmeter",
             layout: .icon(symbolColor: Color.BrandPrimaryGreen), kind: .daily, isDone: false, onTap: {})
        .cardDisplay()
        .padding()
}
