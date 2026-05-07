import SwiftUI

struct OTPInputView: View {
    @Binding var otp: String
    let digitCount: Int = 6

    var digits: [String] {
        var arr = otp.map { String($0) }
        while arr.count < digitCount { arr.append("") }
        return Array(arr.prefix(digitCount))
    }

    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<digitCount, id: \.self) { index in
                OTPCell(digit: digits[index], isFilled: index < otp.count)
            }
        }
        .overlay(
            // Hidden text field captures all input
            TextField("", text: $otp)
                .keyboardType(.numberPad)
                .frame(width: 1, height: 1)
                .opacity(0.001)
                .onChange(of: otp) { newValue in
                    otp = String(newValue.filter { $0.isNumber }.prefix(digitCount))
                }
        )
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.becomeFirstResponder),
                                            to: nil, from: nil, for: nil)
        }
    }
}

private struct OTPCell: View {
    let digit: String
    let isFilled: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .stroke(isFilled ? Color.black : Color(.systemGray4), lineWidth: 1.5)
                .frame(width: 48, height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(.systemGray6))
                )

            Text(digit)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.black)
        }
    }
}

#Preview {
    OTPInputView(otp: .constant("123"))
        .padding()
}
