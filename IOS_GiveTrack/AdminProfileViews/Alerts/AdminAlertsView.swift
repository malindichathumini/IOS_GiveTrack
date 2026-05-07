import SwiftUI

struct AdminAlertsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var alerts = AdminNotification.samples

    private var groups: [NotificationGroup] { [.today, .yesterday, .earlier] }
    private func items(for group: NotificationGroup) -> [AdminNotification] {
        alerts.filter { $0.group == group }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 40, height: 40)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
                Text("Admin Alerts")
                    .font(.system(size: 20, weight: .bold))
                Spacer()
                Button {
                    alerts = alerts.map { var a = $0; a.isRead = true; return a }
                } label: {
                    Text("Mark all read")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(hex: "#1565C0"))
                }
            }
            .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 14)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(groups, id: \.self) { group in
                        let list = items(for: group)
                        if !list.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(group.rawValue)
                                    .font(.system(size: 11, weight: .semibold)).tracking(1)
                                    .foregroundColor(AppTheme.textSecondary)
                                ForEach(list) { notif in
                                    AdminNotifCard(notif: notif) {
                                        if let i = alerts.firstIndex(where: { $0.id == notif.id }) {
                                            alerts[i].isRead = true
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Quick Actions
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Quick Actions")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                        HStack(spacing: 12) {
                            Button {} label: {
                                Text("View Reports")
                                    .font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                                    .frame(maxWidth: .infinity).frame(height: 44)
                                    .background(Color(hex: "#1565C0")).cornerRadius(10)
                            }
                            Button {} label: {
                                Text("Export Data")
                                    .font(.system(size: 14, weight: .semibold)).foregroundColor(AppTheme.textPrimary)
                                    .frame(maxWidth: .infinity).frame(height: 44)
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(.systemGray4), lineWidth: 1))
                            }
                        }
                    }
                    .padding(16).background(Color(.systemGray6)).cornerRadius(14)

                    Spacer().frame(height: 100)
                }
                .padding(.horizontal, 20)
            }
            .background(AppTheme.background)
        }
        .background(AppTheme.background)
        .navigationBarHidden(true)
    }
}

private struct AdminNotifCard: View {
    let notif: AdminNotification
    let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 12) {
                Circle()
                    .fill(notif.isRead ? Color.clear : Color(hex: "#1565C0"))
                    .frame(width: 8, height: 8).padding(.top, 6)
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: notif.emojiBackground))
                    .frame(width: 44, height: 44)
                    .overlay(Text(notif.emoji).font(.system(size: 20)))
                VStack(alignment: .leading, spacing: 4) {
                    Text(notif.title).font(.system(size: 14, weight: .bold)).foregroundColor(AppTheme.textPrimary).multilineTextAlignment(.leading)
                    Text(notif.body).font(.system(size: 13)).foregroundColor(AppTheme.textSecondary).lineSpacing(3).multilineTextAlignment(.leading)
                    Text(notif.timeLabel).font(.system(size: 11)).foregroundColor(Color(.systemGray3)).padding(.top, 2)
                }
                Spacer()
            }
            .padding(14)
            .background(notif.isRead ? Color.white : Color(hex: "#E3F2FD"))
            .cornerRadius(14)
            .shadow(color: .black.opacity(0.04), radius: 6)
        }
        .buttonStyle(.plain)
    }
}

#Preview { AdminAlertsView() }
