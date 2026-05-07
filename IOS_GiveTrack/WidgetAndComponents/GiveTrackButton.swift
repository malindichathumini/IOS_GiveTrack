import SwiftUI

// MARK: - Primary Button
struct GTButton: View {
    let title: String
    var isLoading: Bool = false
    var style: GTButtonStyle = .primary
    let action: () -> Void

    enum GTButtonStyle {
        case primary   // black fill
        case secondary // outlined
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(
                            tint: style == .primary ? .white : .black
                        ))
                } else {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(style == .primary ? .white : .black)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(style == .primary ? Color.black : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.black, lineWidth: style == .secondary ? 1.5 : 0)
            )
        }
        .disabled(isLoading)
        .opacity(isLoading ? 0.7 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isLoading)
    }
}

// MARK: - Face ID / Social Button
struct GTIconButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .medium))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Color.black)
            .cornerRadius(12)
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        GTButton(title: "Sign In", action: {})
        GTButton(title: "Create Account", style: .secondary, action: {})
        GTIconButton(title: "Sign in with Face ID", systemImage: "faceid", action: {})
    }
    .padding()
}
