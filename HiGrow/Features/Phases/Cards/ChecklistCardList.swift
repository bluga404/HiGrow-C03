import SwiftUI

/// Bridge for the old phase screens: shows `checklistTodo` items with the shared `TaskCard`
/// and keeps their `Set<UUID>` of ticked items. It goes away when the screens move to
/// `GrowStore` (items 3.2 and 3.3).
/// The old screens had no kind or missed state, so every row is a normal daily row.
struct ChecklistCardList: View {
    enum Style {
        case text
        case icon(symbolColor: Color)
    }

    let items: [checklistTodo]
    @Binding var checkedItems: Set<UUID>
    var style: Style = .text

    var body: some View {
        TaskCardList(items: items, dividerInset: dividerInset) { item in
            TaskCard(
                text: item.desc,
                title: item.title,
                imageName: item.imageName,
                layout: layout,
                kind: .daily,
                isDone: checkedItems.contains(item.id),
                onTap: { toggle(item) }
            )
        }
    }

    private var layout: TaskCard.Layout {
        switch style {
        case .text: return .text
        case .icon(let color): return .icon(symbolColor: color)
        }
    }

    private var dividerInset: CGFloat {
        switch style {
        case .text: return 16
        case .icon: return 80
        }
    }

    private func toggle(_ item: checklistTodo) {
        if checkedItems.contains(item.id) {
            checkedItems.remove(item.id)
        } else {
            checkedItems.insert(item.id)
        }
    }
}
