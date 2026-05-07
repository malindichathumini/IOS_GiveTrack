import SwiftUI

struct HomeDashboardView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var appVM:  AppViewModel

    @State private var navigateToNotifs    = false
    @State private var navigateToImpact    = false
    @State private var navigateToMap       = false
    @State private var navigateToSchedule  = false
    @State private var navigateToHistory   = false
    @State private var showNotificationCenter = false

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning,"
        case 12..<17: return "Good afternoon,"
        default:      return "Good evening,"
        }
    }

    private var firstName: String {
        authVM.currentUser?.fullName.components(separatedBy: " ").first ?? "there"
    }

    private var totalDonatedText: String {
        appVM.totalDonated > 0 ? "$\(Int(appVM.totalDonated))" : "$0"
    }

    private var causesText: String { "\(appVM.causesSupported)" }
    private var livesText:  String { "\(appVM.livesImpacted)" }
    private var treesText:  String { "\(appVM.treesPlanted)" }

    private var impactBannerText: String {
        guard let latest = appVM.donations.first else {
            return "Make your first donation to start making an impact! 💚"
        }
        let amount = Int(latest.amount)
        let meals  = amount / 2
        return "Your $\(amount) donation provided \(meals) meals to families in need! 🍱"
    }

    private var quickActions: [QuickAction] {
        [
            QuickAction(emoji: "📊", title: "My Impact",
                        bgColor: AppTheme.primaryLight, fgColor: AppTheme.primary,
                        action: { navigateToImpact = true }),
            QuickAction(emoji: "🗺️", title: "Impact Map",
                        bgColor: Color(hex: "#E3F2FD"), fgColor: Color(hex: "#1565C0"),
                        action: { navigateToMap = true }),
            QuickAction(emoji: "📅", title: "Schedule",
                        bgColor: Color(hex: "#FFF9C4"), fgColor: Color(hex: "#F59E0B"),
                        action: { navigateToSchedule = true }),
            QuickAction(emoji: "📜", title: "History",
                        bgColor: Color(hex: "#EDE7F6"), fgColor: Color(hex: "#6D28D9"),
                        action: { navigateToHistory = true })
        ]
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(greeting)
                                    .font(.system(size: 15))
                                    .foregroundColor(.white.opacity(0.85))
                                Text("\(firstName) 🌱")
                                    .font(.system(size: 26, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            Spacer()
                            
                            Button {
                                showNotificationCenter = true
                            } label: {
                                ZStack(alignment: .topTrailing) {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.2))
                                        .frame(width: 44, height: 44)
                                        .overlay(
                                            Image(systemName: "bell.fill")
                                                .font(.system(size: 20))
                                                .foregroundColor(.white)
                                        )
                                }
                            }
                            .sheet(isPresented: $showNotificationCenter) {
                                NotificationCenterView()
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 20)

                        LazyVGrid(
                            columns: [GridItem(.flexible(), spacing: 12),
                                      GridItem(.flexible(), spacing: 12)],
                            spacing: 12
                        ) {
                            StatCardView(
                                value: totalDonatedText,
                                label: "Total donated"
                            )
                            StatCardView(
                                value: causesText,
                                label: "Causes supported"
                            )
                            StatCardView(
                                value: livesText,
                                label: "Lives impacted"
                            )
                            StatCardView(
                                value: treesText,
                                label: "Trees planted",
                                emoji: "🌳"
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }
                    .background(AppTheme.primary)

                    VStack(alignment: .leading, spacing: 24) {
                        HStack(alignment: .top, spacing: 12) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(AppTheme.primary)
                                .frame(width: 40, height: 40)
                                .overlay(Text("🛡️").font(.system(size: 18)))
                            Text(impactBannerText)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(AppTheme.primary)
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(14)
                        .background(AppTheme.primaryLight)
                        .cornerRadius(14)

                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Urgent Causes")
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundColor(AppTheme.textPrimary)
                                Spacer()
                                NavigationLink(destination: ExploreCausesView()) {
                                    Text("See all")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(AppTheme.primary)
                                }
                            }

                            if appVM.isLoadingCauses {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                                    .padding()
                            } else if appVM.urgentCauses.isEmpty {
                                ForEach(Cause.samples.prefix(2)) { cause in
                                    NavigationLink(destination: CauseDetailView(cause: cause)) {
                                        CauseCardView(cause: cause)
                                    }
                                    .buttonStyle(.plain)
                                }
                            } else {
                                ForEach(appVM.urgentCauses.prefix(2)) { cause in
                                    NavigationLink(destination: CauseDetailView(cause: cause)) {
                                        CauseCardView(cause: cause)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Quick Actions")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                            QuickActionsView(actions: quickActions)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 100)
                    .background(AppTheme.background)
                }
            }
            .background(AppTheme.background.ignoresSafeArea())
            .ignoresSafeArea(edges: .top)
            .navigationBarHidden(true)
            .onAppear {
                if let uid = authVM.currentUser?.id {
                    appVM.boot(userId: uid)
                }
            }
            .navigationDestination(isPresented: $navigateToNotifs)   { NotificationCenterView() }
            .navigationDestination(isPresented: $navigateToImpact)   { ImpactVisualizerView() }
            .navigationDestination(isPresented: $navigateToMap)      { ImpactMapView() }
            .navigationDestination(isPresented: $navigateToSchedule) { ScheduleView() }
            .navigationDestination(isPresented: $navigateToHistory)  { DonationHistoryView() }
        }
    }
}

#Preview {
    HomeDashboardView()
        .environmentObject({
            let vm = AuthViewModel()
            vm.currentUser = GiveTrackUser(
                fullName: "Sarah Johnson",
                email: "sarah@example.com",
                role: .donor,
                interests: ["Clean Water", "Education"]
            )
            return vm
        }())
        .environmentObject(AppViewModel.shared)
}
