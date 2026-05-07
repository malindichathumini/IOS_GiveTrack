import SwiftUI

struct CustomAmountView: View {
    @Binding var customAmount: String
    var cause: Cause?
    var onSet: (Double) -> Void
    @Environment(\.dismiss) private var dismiss

    private var numericValue: Double { Double(customAmount) ?? 0 }

    private var impactMessage: String {
        guard let cause, numericValue > 0 else { return "" }
        let impact = cause.donationImpacts
            .filter { $0.amount <= numericValue }
            .max(by: { $0.amount < $1.amount })
        if let impact {
            return "= \(impact.description)"
        }
        return ""
    }

    var body: some View {
        VStack(spacing: 0) {
            // Nav
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 40, height: 40)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
                Text("Custom Amount")
                    .font(.system(size: 20, weight: .bold))
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 24)

            Text("Enter any amount you'd like to donate")
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSecondary)

            Spacer().frame(height: 32)

            // Amount display
            VStack(spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("$")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(customAmount.isEmpty ? "0" : customAmount)
                        .font(.system(size: 56, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                }
                Rectangle()
                    .fill(AppTheme.primary)
                    .frame(height: 2)
                    .frame(width: 120)

                if !impactMessage.isEmpty {
                    Text(impactMessage)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppTheme.primary)
                        .padding(.top, 4)
                }
            }

            Spacer().frame(height: 40)

            // Keypad
            VStack(spacing: 12) {
                ForEach([["1","2","3"],["4","5","6"],["7","8","9"],[".","0","⌫"]], id: \.self) { row in
                    HStack(spacing: 12) {
                        ForEach(row, id: \.self) { key in
                            KeypadButton(key: key) {
                                handleKey(key)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 24)

            Spacer().frame(height: 16)

            // Minimum note
            Text("Minimum donation: $1")
                .font(.system(size: 12))
                .foregroundColor(AppTheme.textSecondary)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(Color(hex: "#FFF9C4"))
                .cornerRadius(8)
                .padding(.horizontal, 24)

            Spacer().frame(height: 20)

            GTButton(title: "Set Amount") {
                guard numericValue >= 1 else { return }
                onSet(numericValue)
                dismiss()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(Color.white)
    }

    private func handleKey(_ key: String) {
        switch key {
        case "⌫":
            if !customAmount.isEmpty { customAmount.removeLast() }
        case ".":
            if !customAmount.contains(".") { customAmount += "." }
        default:
            if customAmount == "0" { customAmount = key }
            else if customAmount.count < 8 { customAmount += key }
        }
    }
}

private struct KeypadButton: View {
    let key: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if key == "⌫" {
                    Image(systemName: "delete.backward")
                        .font(.system(size: 20, weight: .medium))
                } else {
                    Text(key)
                        .font(.system(size: 22, weight: .medium))
                }
            }
            .foregroundColor(AppTheme.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(Color(.systemGray6))
            .cornerRadius(14)
        }
    }
}

#Preview {
    CustomAmountView(customAmount: .constant("75"), cause: Cause.samples[0]) { _ in }
}
