import SwiftUI

struct SummaryRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.BodyMedium)
                .foregroundColor(Color.NeutralDisabledText)

            Spacer()

            Text(value)
                .font(.BodyMediumSemibold)
                .foregroundColor(Color.NeutralPrimaryBlack)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    SummaryRow(label: "Total Task", value: "5 item")
}
