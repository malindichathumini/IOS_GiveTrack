import SwiftUI

struct StepIndicator: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...total, id: \.self) { step in
                RoundedRectangle(cornerRadius: 3)
                    .fill(step <= current ? Color.black : Color(.systemGray4))
                    .frame(height: 4)
                    .animation(.easeInOut(duration: 0.3), value: current)
            }
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        StepIndicator(current: 1, total: 3)
        StepIndicator(current: 2, total: 3)
        StepIndicator(current: 3, total: 3)
    }
    .padding()
}
