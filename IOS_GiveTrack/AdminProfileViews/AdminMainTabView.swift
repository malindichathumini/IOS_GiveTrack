import SwiftUI

enum AdminTabItem: Int, CaseIterable {
    case dashboard, campaigns, alerts, profile

    var title: String {
        switch self {
        case .dashboard:  return "Dashboard"
        case .campaigns:  return "Campaigns"
        case .alerts:     return "Alerts"
        case .profile:    return "Profile"
        }
    }

    var icon: String {
        switch self {
        case .dashboard:  return "chart.bar.fill"
        case .campaigns:  return "heart.text.square.fill"
        case .alerts:     return "bell.fill"
        case .profile:    return "person.fill"
        }
    }
}

struct AdminMainTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedTab: AdminTabItem = .dashboard

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .dashboard:
                    AdminDashboardView()
                case .campaigns:
                    NavigationStack { CreateCampaignView() }
                case .alerts:
                    NavigationStack { AdminAlertsView() }
                case .profile:
                    ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Admin Tab Bar (blue theme)
            AdminTabBar(selected: $selectedTab)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

private struct AdminTabBar: View {
    @Binding var selected: AdminTabItem

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AdminTabItem.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) { selected = tab }
                } label: {
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(selected == tab ? Color(hex: "#E3F2FD") : Color.clear)
                            .frame(width: 44, height: 44)
                            .overlay(
                                Image(systemName: tab.icon)
                                    .font(.system(size: 18))
                                    .foregroundColor(selected == tab ? Color(hex: "#1565C0") : Color(.systemGray3))
                            )
                        Text(tab.title)
                            .font(.system(size: 10, weight: selected == tab ? .semibold : .regular))
                            .foregroundColor(selected == tab ? Color(hex: "#1565C0") : Color(.systemGray3))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 10)
        .padding(.bottom, 28)
        .background(Color.white.shadow(color: .black.opacity(0.08), radius: 12, y: -4))
    }
}

#Preview {
    AdminMainTabView().environmentObject(AuthViewModel())
}
