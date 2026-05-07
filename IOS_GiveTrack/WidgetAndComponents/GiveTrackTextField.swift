import SwiftUI

struct GTTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default

    @State private var isRevealed: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.8)
                .foregroundColor(.gray)

            ZStack(alignment: .trailing) {
                if isSecure && !isRevealed {
                    SecureField(placeholder, text: $text)
                        .fieldStyle()
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(keyboardType)
                        .autocapitalization(keyboardType == .emailAddress ? .none : .words)
                        .autocorrectionDisabled(keyboardType == .emailAddress)
                        .fieldStyle()
                }

                if isSecure {
                    Button(action: { isRevealed.toggle() }) {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .padding(.trailing, 14)
                    }
                }
            }
        }
    }
}

private extension View {
    func fieldStyle() -> some View {
        self
            .font(.system(size: 15))
            .padding(.horizontal, 14)
            .frame(height: 50)
            .background(Color(.systemGray6))
            .cornerRadius(10)
    }
}

#Preview {
    VStack(spacing: 16) {
        GTTextField(label: "EMAIL ADDRESS", placeholder: "your.email@example.com", text: .constant(""))
        GTTextField(label: "PASSWORD", placeholder: "Create a password", text: .constant(""), isSecure: true)
    }
    .padding()
}
