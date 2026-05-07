

import SwiftUI

enum TabItem: Int, CaseIterable {
    case home, explore, donate, impact, profile

    var title: String {
        switch self {
        case .home:    return "Home"
        case .explore: return "Explore"
        case .donate:  return "Donate"
        case .impact:  return "Impact"
        case .profile: return "Profile"
        }
    }

    var icon: String {
        switch self {
        case .home:    return "house.fill"
        case .explore: return "magnifyingglass"
        case .donate:  return "heart.fill"
        case .impact:  return "chart.bar.fill"
        case .profile: return "person.fill"
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedTab: TabItem = .home

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .home:
                    HomeDashboardView()
                case .explore:
                    ExploreCausesView()
                case .donate:
                    NavigationStack {
                        DonateFlowView(cause: Cause.samples[0])
                    }
                case .impact:
                    NavigationStack {
                        ImpactVisualizerView()
                    }
                case .profile:
                    ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            GTTabBar(selected: $selectedTab)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Custom Tab Bar
struct GTTabBar: View {
    @Binding var selected: TabItem

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) { selected = tab }
                } label: {
                    VStack(spacing: 4) {
                        if tab == .donate {
                            ZStack {
                                Circle()
                                    .fill(AppTheme.primary)
                                    .frame(width: 52, height: 52)
                                    .shadow(color: AppTheme.primary.opacity(0.4), radius: 8, y: 4)
                                Image(systemName: tab.icon)
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                            .offset(y: -12)
                        } else {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(selected == tab ? AppTheme.primaryLight : Color.clear)
                                .frame(width: 44, height: 44)
                                .overlay(
                                    Image(systemName: tab.icon)
                                        .font(.system(size: 18))
                                        .foregroundColor(selected == tab ? AppTheme.primary : Color(.systemGray3))
                                )
                            Text(tab.title)
                                .font(.system(size: 10, weight: selected == tab ? .semibold : .regular))
                                .foregroundColor(selected == tab ? AppTheme.primary : Color(.systemGray3))
                        }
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
    MainTabView().environmentObject(AuthViewModel())
}
