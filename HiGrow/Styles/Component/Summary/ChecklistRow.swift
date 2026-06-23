import SwiftUI

struct ChecklistRow: View {
    let item: checklistTodo

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(Color.SuccessPrimaryGreen)
                .font(.system(size: 18))

            Text(item.desc)
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralPrimaryBlack)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    ChecklistRow(item: checklistTodo(desc: "Sample task"))
}
