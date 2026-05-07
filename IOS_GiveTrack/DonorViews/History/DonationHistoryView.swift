import SwiftUI

struct DonationHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var navigateToCert = false
    let donations = Donation.samples

    // Bar chart data
    let chartData: [(month: String, amount: Double)] = [
        ("Sep", 80), ("Oct", 120), ("Nov", 160), ("Dec", 200),
        ("Jan", 140), ("Feb", 0), ("Mar", 25)
    ]
    let maxAmount: Double = 200

    private var dateFormatter: DateFormatter {
        let f = DateFormatter(); f.dateFormat = "MMM d, yyyy"; return f
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                HStack(spacing: 12) {
                    Button { dismiss() } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(width: 40, height: 40)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                    }
                    Text("Donation History")
                        .font(.system(size: 20, weight: .bold))
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 14)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Summary card with bar chart
                        VStack(alignment: .leading, spacing: 16) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Total donated")
                                        .font(.system(size: 12)).foregroundColor(AppTheme.primary)
                                    Text("$1,240")
                                        .font(.system(size: 28, weight: .bold)).foregroundColor(AppTheme.primary)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("This year")
                                        .font(.system(size: 12)).foregroundColor(AppTheme.primary)
                                    Text("$640")
                                        .font(.system(size: 28, weight: .bold)).foregroundColor(AppTheme.primary)
                                }
                            }

                            // Mini bar chart
                            HStack(alignment: .bottom, spacing: 6) {
                                ForEach(chartData, id: \.month) { item in
                                    VStack(spacing: 4) {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(item.amount > 0 ? AppTheme.primary : Color(.systemGray5))
                                            .frame(height: item.amount > 0 ? CGFloat(item.amount / maxAmount * 60) : 8)
                                        Text(item.month)
                                            .font(.system(size: 10))
                                            .foregroundColor(AppTheme.textSecondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                            .frame(height: 80)
                        }
                        .padding(16)
                        .background(AppTheme.primaryLight)
                        .cornerRadius(16)

                        // Recent donations
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recent Donations")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)

                            ForEach(donations) { donation in
                                DonationHistoryCard(donation: donation, dateFormatter: dateFormatter)
                            }
                        }

                        GTButton(title: "View Impact Certificate 📄") {
                            navigateToCert = true
                        }

                        Spacer().frame(height: 100)
                    }
                    .padding(.horizontal, 20)
                }
                .background(AppTheme.background)
            }
            .background(AppTheme.background)
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $navigateToCert) { CertificateView() }
        }
    }
}

private struct DonationHistoryCard: View {
    let donation: Donation
    let dateFormatter: DateFormatter

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
                .frame(width: 48, height: 48)
                .overlay(Text(donation.causeEmoji).font(.system(size: 24)))

            VStack(alignment: .leading, spacing: 3) {
                Text(donation.causeTitle)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(dateFormatter.string(from: donation.date)
                     + (donation.isRecurring ? " · Recurring" : ""))
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text("-$\(Int(donation.amount))")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                HStack(spacing: 3) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(AppTheme.primary)
                    Text(donation.status.rawValue)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(AppTheme.primary)
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.04), radius: 6)
    }
}

#Preview { DonationHistoryView() }
