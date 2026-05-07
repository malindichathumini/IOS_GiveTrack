import SwiftUI

struct CertificateView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var appVM: AppViewModel

    @State private var pdfURL: URL?       = nil
    @State private var showShareSheet     = false
    @State private var isGeneratingPDF    = false

    private var userName: String {
        authVM.currentUser?.fullName ?? "Donor"
    }

    private var totalDonated: Double {
        appVM.totalDonated
    }

    private var causeNames: [String] {
        let names = Set(appVM.donations.map { $0.causeTitle })
        return Array(names)
    }

    private var meals:    Int { Int(totalDonated / 2) }
    private var trees:    Int { appVM.treesPlanted }
    private var families: Int { Int(totalDonated / 100) }
    private var months:   Int { Int(totalDonated / 150) }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "MMM yyyy"
        return f.string(from: Date())
    }

    var body: some View {
        VStack(spacing: 0) {
            // Nav
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 40, height: 40)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
                Text("My Certificate")
                    .font(.system(size: 20, weight: .bold))
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 20)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {

                    // No donations state
                    if totalDonated == 0 {
                        VStack(spacing: 20) {
                            Image(systemName: "doc.text")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                            Text("No Impact Yet")
                                .font(.title2)
                                .fontWeight(.medium)
                            Text("Make your first donation to generate your impact certificate")
                                .font(.caption)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                            GTButton(title: "Make a Donation →") {
                                dismiss()
                            }
                        }
                        .padding(.top, 80)
                    } else {
                        // Certificate card
                        VStack(spacing: 0) {
                            VStack(spacing: 8) {
                                HStack(spacing: 8) {
                                    Text("💚").font(.system(size: 20))
                                    Text("GiveTrack")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                            .background(AppTheme.primary)
                            .cornerRadius(16, corners: [.topLeft, .topRight])

                            VStack(spacing: 16) {
                                Text("Certificate of Impact")
                                    .font(.system(size: 20, weight: .bold, design: .serif))
                                    .foregroundColor(AppTheme.textPrimary)

                                Text("This certifies that \(userName) has made")
                                    .font(.system(size: 13))
                                    .foregroundColor(AppTheme.textSecondary)
                                    .multilineTextAlignment(.center)

                                Text("$\(Int(totalDonated))")
                                    .font(.system(size: 42, weight: .bold))
                                    .foregroundColor(AppTheme.primary)

                                Text("in total verified donations · \(dateString)")
                                    .font(.system(size: 12))
                                    .foregroundColor(AppTheme.textSecondary)
                                    .multilineTextAlignment(.center)

                                HStack(spacing: 0) {
                                    CertStat(emoji: "🍱", value: "\(meals)",    label: "Meals")
                                    CertStat(emoji: "🌳", value: "\(trees)",    label: "Trees")
                                    CertStat(emoji: "💧", value: "\(families)", label: "Families")
                                    CertStat(emoji: "📚", value: "\(months)",   label: "Months")
                                }

                                Divider()

                                if !causeNames.isEmpty {
                                    VStack(spacing: 8) {
                                        Text("Causes supported:")
                                            .font(.system(size: 12))
                                            .foregroundColor(AppTheme.textSecondary)
                                        ScrollView(.horizontal, showsIndicators: false) {
                                            HStack(spacing: 8) {
                                                ForEach(causeNames.prefix(5), id: \.self) { cause in
                                                    Text(cause)
                                                        .font(.system(size: 12, weight: .medium))
                                                        .foregroundColor(AppTheme.textPrimary)
                                                        .padding(.horizontal, 12)
                                                        .padding(.vertical, 5)
                                                        .background(Color(.systemGray6))
                                                        .cornerRadius(20)
                                                }
                                            }
                                        }
                                    }
                                }

                                HStack(spacing: 6) {
                                    Image(systemName: "checkmark.seal.fill")
                                        .foregroundColor(AppTheme.primary)
                                        .font(.system(size: 14))
                                    Text("Verified by GiveTrack · \(dateString)")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(AppTheme.primary)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(AppTheme.primaryLight)
                                .cornerRadius(20)
                            }
                            .padding(20)
                            .background(Color.white)
                            .cornerRadius(16, corners: [.bottomLeft, .bottomRight])
                        }
                        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)

                        // Action buttons
                        VStack(spacing: 12) {
                            GTButton(title: "🔗  Share Certificate") {
                                generatePDFAndShare()
                            }

                            GTButton(title: isGeneratingPDF ? "Generating PDF..." : "⬇️  Download PDF",
                                     style: .secondary) {
                                generatePDFAndSave()
                            }
                            .disabled(isGeneratingPDF)
                        }
                    }

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .background(AppTheme.background)
        .navigationBarHidden(true)
        .sheet(isPresented: $showShareSheet) {
            if let url = pdfURL {
                ShareSheet(items: [url])
            }
        }
    }

    private func generatePDFAndShare() {
        guard totalDonated > 0 else { return }
        isGeneratingPDF = true
        Task {
            let url = PDFService.shared.generateCertificate(
                userName:     userName,
                totalDonated: totalDonated,
                meals:        meals,
                trees:        trees,
                families:     families,
                months:       months,
                causes:       causeNames,
                date:         dateString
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

    private func generatePDFAndSave() {
        guard totalDonated > 0 else { return }
        isGeneratingPDF = true
        Task {
            let url = PDFService.shared.generateCertificate(
                userName:     userName,
                totalDonated: totalDonated,
                meals:        meals,
                trees:        trees,
                families:     families,
                months:       months,
                causes:       causeNames,
                date:         dateString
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
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

private struct CertStat: View {
    let emoji: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(emoji).font(.system(size: 22))
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    CertificateView()
        .environmentObject(AuthViewModel())
        .environmentObject(AppViewModel.shared)
}
