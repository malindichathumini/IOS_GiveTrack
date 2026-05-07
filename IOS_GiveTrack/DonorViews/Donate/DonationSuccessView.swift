import SwiftUI

struct DonationSuccessView: View {
    let cause: Cause?
    let amount: Double
    let userName: String
    var onViewImpact: () -> Void      = {}
    var onGetCertificate: () -> Void  = {}
    var onBackHome: () -> Void        = {}

    @State private var pdfURL: URL?      = nil
    @State private var showShareSheet    = false
    @State private var isGeneratingPDF   = false

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: Date())
    }

    private var immediateImpact: DonationImpact? {
        cause?.donationImpacts
            .filter { $0.amount <= amount }
            .max(by: { $0.amount < $1.amount })
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Spacer().frame(height: 40)

                // Confetti circle
                ZStack {
                    Circle()
                        .fill(AppTheme.primary)
                        .frame(width: 90, height: 90)
                    Text("🎉").font(.system(size: 40))
                }

                Spacer().frame(height: 24)

                Text("Donation Confirmed!")
                    .font(.system(size: 26, weight: .bold))
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 8)

                Text("Thank you \(userName)! Your $\(Int(amount)) is\nalready making a difference.")
                    .font(.system(size: 14))
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Spacer().frame(height: 24)

                // Immediate impact card
                if let impact = immediateImpact {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Immediate Impact")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(AppTheme.primary)

                        HStack(spacing: 12) {
                            Text(cause?.categoryEmoji ?? "💧")
                                .font(.system(size: 32))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(impactHighlight(impact.description))
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(AppTheme.textPrimary)
                                Text(impactSubtitle(impact.description))
                                    .font(.system(size: 13))
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(AppTheme.primaryLight)
                    .cornerRadius(14)
                }

                Spacer().frame(height: 16)

                // Donation receipt
                VStack(spacing: 0) {
                    HStack {
                        Text("Donation Receipt")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(AppTheme.textSecondary)
                        Spacer()
                    }
                    .padding(.bottom, 12)

                    ReceiptRow(label: "Amount", value: "$\(String(format: "%.2f", amount))")
                    Divider()
                    ReceiptRow(label: "Cause",  value: cause?.title ?? "—")
                    Divider()
                    ReceiptRow(label: "Date",   value: dateString)
                }
                .padding(16)
                .background(Color(.systemGray6))
                .cornerRadius(14)

                Spacer().frame(height: 28)

                VStack(spacing: 12) {
                    // View Impact
                    GTButton(title: "View My Impact 📊") {
                        onViewImpact()
                    }

                    // Get Certificate → navigates to CertificateView
                    Button {
                        onGetCertificate()
                    } label: {
                        HStack(spacing: 8) {
                            Text("Get Certificate")
                                .font(.system(size: 16, weight: .semibold))
                            Text("📄")
                        }
                        .foregroundColor(AppTheme.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(AppTheme.primary, lineWidth: 1.5)
                        )
                    }

                    // Download PDF directly from success screen
                    Button {
                        downloadPDF()
                    } label: {
                        HStack(spacing: 8) {
                            if isGeneratingPDF {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.primary))
                                    .scaleEffect(0.8)
                                Text("Generating...")
                                    .font(.system(size: 16, weight: .semibold))
                            } else {
                                Text("⬇️  Download PDF Receipt")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .foregroundColor(AppTheme.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(AppTheme.primary.opacity(0.5), lineWidth: 1.5)
                        )
                    }
                    .disabled(isGeneratingPDF)

                    // Back to Home
                    GTButton(title: "Back to Home", style: .secondary) {
                        onBackHome()
                    }
                }

                Spacer().frame(height: 40)
            }
            .padding(.horizontal, 24)
        }
        .background(Color.white)
        .navigationBarHidden(true)
        .sheet(isPresented: $showShareSheet) {
            if let url = pdfURL {
                ShareSheet(items: [url])
            }
        }
    }

    // MARK: - Download PDF
    private func downloadPDF() {
        isGeneratingPDF = true
        let dateLabel = dateString

        Task {
            let meals    = Int(amount / 2)
            let trees    = Int(amount / 70)
            let families = Int(amount / 100)
            let months   = Int(amount / 150)

            let url = PDFService.shared.generateCertificate(
                userName:     userName,
                totalDonated: amount,
                meals:        meals,
                trees:        trees,
                families:     families,
                months:       months,
                causes:       [cause?.title ?? "General Donation"],
                date:         dateLabel
            )

            await MainActor.run {
                isGeneratingPDF = false
                if let url {
                    pdfURL = url
                    showShareSheet = true
                }
            }
        }
    }

    private func impactHighlight(_ desc: String) -> String {
        let parts = desc.components(separatedBy: " ")
        return parts.prefix(2).joined(separator: " ")
    }

    private func impactSubtitle(_ desc: String) -> String {
        let parts = desc.components(separatedBy: " ")
        return parts.dropFirst(2).joined(separator: " ")
    }
}

private struct ReceiptRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(AppTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppTheme.textPrimary)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    DonationSuccessView(
        cause: Cause.samples[0],
        amount: 25,
        userName: "Sarah"
    )
}
