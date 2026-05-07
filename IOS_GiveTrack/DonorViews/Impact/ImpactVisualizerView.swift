import SwiftUI

struct ImpactVisualizerView: View {
    @Environment(\.dismiss)       private var dismiss
    @EnvironmentObject var appVM:  AppViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @State private var navigateToMap         = false
    @State private var navigateToCertificate = false

    // MARK: - Real computed stats
    private var totalDonated:    Double { appVM.totalDonated }
    private var causesSupported: Int    { appVM.causesSupported }
    private var livesImpacted:   Int    { appVM.livesImpacted }
    private var treesPlanted:    Int    { appVM.treesPlanted }
    private var mealsProvided:   Int    { Int(totalDonated / 2) }
    private var familiesWater:   Int    { Int(totalDonated / 100) }
    private var schoolMonths:    Int    { Int(totalDonated / 150) }

    // MARK: - Triple bottom line
    // Matches your actual Cause.swift categories:
    // People  → "Clean Water", "Hunger Relief", "Healthcare", "Education"
    // Planet  → "Environment", "Reforestation"
    // Community → everything else
    private var peopleCats:    [String] { ["Clean Water", "Hunger Relief", "Healthcare", "Education"] }
    private var planetCats:    [String] { ["Environment", "Reforestation"] }

    private var peopleAmount: Double {
        appVM.donations
            .filter { d in peopleCats.contains(where: { d.causeTitle.contains($0) }) }
            .reduce(0) { $0 + $1.amount }
    }

    private var planetAmount: Double {
        appVM.donations
            .filter { d in planetCats.contains(where: { d.causeTitle.contains($0) }) }
            .reduce(0) { $0 + $1.amount }
    }

    private var communityAmount: Double {
        max(0, totalDonated - peopleAmount - planetAmount)
    }

    private var peoplePercent: Int {
        totalDonated > 0 ? Int((peopleAmount / totalDonated) * 100) : 0
    }

    private var planetPercent: Int {
        totalDonated > 0 ? Int((planetAmount / totalDonated) * 100) : 0
    }

    private var communityPercent: Int {
        totalDonated > 0 ? max(0, 100 - peoplePercent - planetPercent) : 0
    }

    // MARK: - Achievements list
    private var achievements: [(emoji: String, value: String, label: String, bg: String)] {[
        ("🍱", "\(mealsProvided)",  "Meals provided to families",  "#FFF9C4"),
        ("🌳", "\(treesPlanted)",   "Trees planted this year",     "#E8F5E9"),
        ("💧", "\(familiesWater)",  "Families with clean water",   "#E3F2FD"),
        ("📚", "\(schoolMonths)",   "Children's school months",    "#EDE7F6")
    ]}

    // MARK: - Milestone text
    private var milestoneText: String {
        if totalDonated == 0 {
            return "Make your first donation to start your impact journey! 💚"
        } else if livesImpacted >= 100 {
            return "You've helped over \(livesImpacted) people! Incredible impact! 🌟"
        } else if livesImpacted >= 50 {
            return "You've helped \(livesImpacted) people this year. Amazing impact!"
        } else if livesImpacted >= 10 {
            return "You've already helped \(livesImpacted) people. Keep going!"
        } else {
            return "Every dollar counts! You've helped \(livesImpacted) people so far."
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {

                    // ── Green header ───────────────────────────────
                    VStack(spacing: 6) {
                        Text("Your Total Impact")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.85))

                        Text(totalDonated > 0 ? "$\(Int(totalDonated))" : "$0")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.white)
                            .contentTransition(.numericText())
                            .animation(.spring(), value: totalDonated)

                        Text(
                            causesSupported > 0
                                ? "donated across \(causesSupported) cause\(causesSupported == 1 ? "" : "s")"
                                : "Start donating to see your impact"
                        )
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.85))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 36)
                    .background(AppTheme.primary)

                    VStack(alignment: .leading, spacing: 24) {

                        // ── Triple Bottom Line ─────────────────────
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Triple Bottom Line Breakdown")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)

                            if totalDonated == 0 {
                                Text("Make donations to see your breakdown")
                                    .font(.system(size: 13))
                                    .foregroundColor(AppTheme.textSecondary)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding(.vertical, 20)
                            } else {
                                HStack(spacing: 20) {
                                    DonutChart(
                                        percent: peoplePercent,
                                        color:   AppTheme.primary,
                                        label:   "People",
                                        emoji:   "👥"
                                    )
                                    DonutChart(
                                        percent: planetPercent,
                                        color:   Color(hex: "#F59E0B"),
                                        label:   "Planet",
                                        emoji:   "🌿"
                                    )
                                    DonutChart(
                                        percent: communityPercent,
                                        color:   Color(hex: "#1565C0"),
                                        label:   "Community",
                                        emoji:   "🏘️"
                                    )
                                }
                                .frame(maxWidth: .infinity)
                                .animation(.spring(), value: peoplePercent)
                            }
                        }

                        // ── What You've Achieved ───────────────────
                        VStack(alignment: .leading, spacing: 12) {
                            Text("What You've Achieved")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)

                            ForEach(achievements, id: \.label) { item in
                                AchievementRow(
                                    emoji:   item.emoji,
                                    value:   item.value,
                                    label:   item.label,
                                    bgColor: Color(hex: item.bg)
                                )
                            }
                        }

                        // ── Milestone banner ───────────────────────
                        HStack(alignment: .top, spacing: 10) {
                            Text(totalDonated == 0 ? "🌱" : "🏆")
                            VStack(alignment: .leading, spacing: 4) {
                                Text(totalDonated == 0 ? "Start Your Journey" : "Milestone Reached!")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(AppTheme.primary)
                                Text(milestoneText)
                                    .font(.system(size: 13))
                                    .foregroundColor(AppTheme.textSecondary)
                                    .lineSpacing(3)
                            }
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppTheme.primaryLight)
                        .cornerRadius(12)

                        // ── Map button ─────────────────────────────
                        Button { navigateToMap = true } label: {
                            HStack {
                                Text("View Impact Map 🗺️")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(AppTheme.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(AppTheme.primary)
                            }
                            .padding(16)
                            .background(AppTheme.primaryLight)
                            .cornerRadius(12)
                        }

                        GTButton(title: "Download Impact Report 📄") {
                            navigateToCertificate = true
                        }

                        Spacer().frame(height: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .background(AppTheme.background)
                }
            }
            .ignoresSafeArea(edges: .top)
            .background(AppTheme.background)
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $navigateToMap) {
                ImpactMapView()
            }
            .navigationDestination(isPresented: $navigateToCertificate) {
                CertificateView()
                    .environmentObject(appVM)
                    .environmentObject(authVM)
            }
        }
    }
}

// MARK: - Donut Chart
private struct DonutChart: View {
    let percent: Int
    let color:   Color
    let label:   String
    let emoji:   String

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 10)
                    .frame(width: 72, height: 72)
                Circle()
                    .trim(from: 0, to: CGFloat(percent) / 100)
                    .stroke(
                        color,
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 72, height: 72)
                    .animation(.spring(), value: percent)
                Text("\(percent)%")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
            }
            HStack(spacing: 4) {
                Text(emoji).font(.system(size: 12))
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Achievement Row
private struct AchievementRow: View {
    let emoji:   String
    let value:   String
    let label:   String
    let bgColor: Color

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 12)
                .fill(bgColor)
                .frame(width: 52, height: 52)
                .overlay(Text(emoji).font(.system(size: 26)))
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .contentTransition(.numericText())
                Text(label)
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
            }
            Spacer()
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}

#Preview {
    ImpactVisualizerView()
        .environmentObject(AppViewModel.shared)
        .environmentObject(AuthViewModel())
}
