import SwiftUI

struct QuickAction: Identifiable {
    let id = UUID()
    let emoji: String
    let title: String
    let bgColor: Color
    let fgColor: Color
    let action: () -> Void
}

struct QuickActionsView: View {
    let actions: [QuickAction]

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(actions) { item in
                Button(action: item.action) {
                    VStack(spacing: 10) {
                        Text(item.emoji)
                            .font(.system(size: 28))
                        Text(item.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(item.fgColor)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 90)
                    .background(item.bgColor)
                    .cornerRadius(16)
                }
            }
        }
    }
}
