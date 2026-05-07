import SwiftUI

struct StatCardView: View {
    let value: String
    let label: String
    var emoji: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)
                if let emoji {
                    Text(emoji)
                        .font(.system(size: 18))
                }
            }
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.75))
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white.opacity(0.15))
        .cornerRadius(16)
    }
}

#Preview {
    ZStack {
        AppTheme.primary.ignoresSafeArea()
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCardView(value: "$1,240", label: "Total donated")
            StatCardView(value: "12", label: "Causes supported")
            StatCardView(value: "248", label: "Lives impacted")
            StatCardView(value: "18", label: "Trees planted", emoji: "🌳")
        }
        .padding()
    }
}
