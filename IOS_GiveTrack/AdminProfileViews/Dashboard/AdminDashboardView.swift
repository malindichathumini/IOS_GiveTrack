import SwiftUI

struct AdminDashboardView: View {
    @State private var navigateToCreate = false
    @State private var selectedCampaign: Cause? = nil
    @State private var navigateToUpdate = false
    @State private var navigateToAlerts = false

    let campaigns = Cause.samples

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Blue header
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Admin Panel")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.8))
                                HStack(spacing: 8) {
                                    Text("Fund Dashboard")
                                        .font(.system(size: 22, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("⚙️").font(.system(size: 18))
                                }
                            }
                            Spacer()
                            Button { navigateToAlerts = true } label: {
                                ZStack(alignment: .topTrailing) {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.2))
                                        .frame(width: 44, height: 44)
                                        .overlay(Text("🔔").font(.system(size: 20)))
                                    Circle().fill(Color.red).frame(width: 10, height: 10).offset(x: 2, y: -2)
                                }
                            }
                        }
                        .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 20)

                        // Stats
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                            AdminStatCard(value: "$48,200", label: "Total funds raised")
                            AdminStatCard(value: "1,240",   label: "Total donors")
                            AdminStatCard(value: "18",       label: "Active causes")
                            AdminStatCard(value: "94%",      label: "Fund utilisation")
                        }
                        .padding(.horizontal, 20).padding(.bottom, 24)
                    }
                    .background(Color(hex: "#1565C0"))

                    // White body
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Text("Active Fund Campaigns")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            Button {
                                navigateToCreate = true
                            } label: {
                                Text("+ New")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(AppTheme.primary)
                            }
                        }

                        ForEach(campaigns) { campaign in
                            AdminCampaignCard(campaign: campaign) {
                                selectedCampaign = campaign
                                navigateToUpdate = true
                            }
                        }

                        Button {
                            navigateToCreate = true
                        } label: {
                            Text("+ Create New Campaign")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(Color(hex: "#1565C0"))
                                .cornerRadius(14)
                        }

                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .background(AppTheme.background)
                }
            }
            .ignoresSafeArea(edges: .top)
            .background(AppTheme.background)
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $navigateToCreate) { CreateCampaignView() }
            .navigationDestination(isPresented: $navigateToAlerts) { AdminAlertsView() }
            .navigationDestination(isPresented: $navigateToUpdate) {
                if let c = selectedCampaign { UpdateImpactView(campaign: c) }
            }
        }
    }
}

private struct AdminStatCard: View {
    let value: String
    let label: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(value).font(.system(size: 24, weight: .bold)).foregroundColor(.white)
            Text(label).font(.system(size: 12)).foregroundColor(.white.opacity(0.75)).lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white.opacity(0.15))
        .cornerRadius(14)
    }
}

private struct AdminCampaignCard: View {
    let campaign: Cause
    let onUpdateImpact: () -> Void

    var progressColor: Color {
        switch campaign.status {
        case .urgent: return Color.red
        case .active: return Color(hex: "#F59E0B")
        default: return AppTheme.primary
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(campaign.categoryEmoji).font(.system(size: 18))
                Text(campaign.title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text("$\(Int(campaign.raisedAmount).formatted())")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.primary)
            }

            Text("Goal: $\(Int(campaign.goalAmount).formatted()) · \(campaign.hoursLeft)h remaining"
                 + (campaign.status == .urgent ? " · ⚠️ Urgent" : ""))
                .font(.system(size: 12))
                .foregroundColor(AppTheme.textSecondary)

            GTProgressBar(progress: campaign.progress, color: progressColor, height: 6)

            HStack(spacing: 10) {
                Button(action: onUpdateImpact) {
                    Text("Update Impact")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .background(Color(hex: "#1565C0"))
                        .cornerRadius(8)
                }
                Button {} label: {
                    Text("Manage")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(.systemGray4), lineWidth: 1))
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}

#Preview { AdminDashboardView() }
