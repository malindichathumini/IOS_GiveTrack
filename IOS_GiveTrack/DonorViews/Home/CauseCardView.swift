import SwiftUI

struct CauseCardView: View {
    let cause: Cause

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Banner
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 0)
                    .fill(Color(hex: cause.bannerColor))
                    .frame(height: 90)

                HStack(spacing: 6) {
                    Text(cause.categoryEmoji)
                        .font(.system(size: 14))
                    Text(cause.category)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 10)
            }

            // Content
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    Text(cause.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    StatusBadge(status: cause.status)
                }

                Text(cause.description)
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(2)
                    .lineSpacing(2)

                GTProgressBar(
                    progress: cause.progress,
                    color: cause.status == .urgent ? AppTheme.primary : Color(hex: "#F59E0B")
                )

                HStack {
                    Text("**$\(Int(cause.raisedAmount).formatted())** raised")
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                    Text(cause.progressPercent)
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .padding(14)
        }
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

private struct CauseStatusBadge: View {
    let status: CauseStatus

    var body: some View {
        Text(status.rawValue)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(badgeColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(badgeColor.opacity(0.12))
            .cornerRadius(20)
    }

    private var badgeColor: Color {
        switch status {
        case .urgent:
            return AppTheme.urgent
        case .active:
            return AppTheme.active
        case .completed:
            return AppTheme.textSecondary
        default:
            return AppTheme.textSecondary
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        ForEach(Cause.samples) { cause in
            CauseCardView(cause: cause)
        }
    }
    .padding()
    .background(AppTheme.background)
}
