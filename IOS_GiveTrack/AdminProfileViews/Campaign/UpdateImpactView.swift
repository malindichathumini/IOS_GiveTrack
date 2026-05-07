import SwiftUI

struct UpdateImpactView: View {
    let campaign: Cause
    @Environment(\.dismiss) private var dismiss

    @State private var families = "12"
    @State private var litres = "24,000"
    @State private var villages = "3"
    @State private var wells = "2"
    @State private var message = "Great progress! We've now reached 12 families with clean water access. Construction of the 4th well is underway and expected to be complete by end of March."
    @State private var notifyDonors = true
    @State private var isLoading = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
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
                    Text("Update Impact")
                        .font(.system(size: 20, weight: .bold))
                }
                .padding(.top, 16).padding(.bottom, 20)

                // Campaign card
                HStack(spacing: 14) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: campaign.bannerColor))
                        .frame(width: 48, height: 48)
                        .overlay(Text(campaign.categoryEmoji).font(.system(size: 22)))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(campaign.title)
                            .font(.system(size: 15, weight: .bold)).foregroundColor(AppTheme.textPrimary)
                        Text("Last updated: Mar 10, 2025")
                            .font(.system(size: 12)).foregroundColor(AppTheme.textSecondary)
                    }
                    Spacer()
                }
                .padding(14).background(AppTheme.primaryLight).cornerRadius(14).padding(.bottom, 24)

                Text("Current Impact Metrics")
                    .font(.system(size: 16, weight: .bold)).foregroundColor(AppTheme.textPrimary)
                    .padding(.bottom, 14)

                VStack(spacing: 14) {
                    GTTextField(label: "Families with clean water access", placeholder: "0", text: $families, keyboardType: .numberPad)
                    GTTextField(label: "Litres of water provided", placeholder: "0", text: $litres, keyboardType: .numberPad)
                    GTTextField(label: "Villages served", placeholder: "0", text: $villages, keyboardType: .numberPad)
                    GTTextField(label: "Wells constructed", placeholder: "0", text: $wells, keyboardType: .numberPad)

                    // Message
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Update message to donors *")
                            .font(.system(size: 13, weight: .medium)).foregroundColor(AppTheme.textPrimary)
                        TextEditor(text: $message)
                            .font(.system(size: 14))
                            .frame(height: 110)
                            .padding(10)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }

                    // Notify toggle
                    HStack(spacing: 12) {
                        Button { withAnimation { notifyDonors.toggle() } } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(notifyDonors ? AppTheme.primary : Color(.systemGray5))
                                    .frame(width: 26, height: 26)
                                if notifyDonors {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                                }
                            }
                        }
                        Text("Notify all donors of this update via push notification")
                            .font(.system(size: 13)).foregroundColor(AppTheme.textPrimary)
                    }

                    // Warning banner
                    if notifyDonors {
                        HStack(alignment: .top, spacing: 10) {
                            Text("📣")
                            VStack(alignment: .leading, spacing: 3) {
                                Text("This will notify \(campaign.donorCount) donors")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(Color(hex: "#E65100"))
                                Text("They will receive a push notification with your update message.")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#E65100"))
                            }
                        }
                        .padding(12).background(Color(hex: "#FFF3E0")).cornerRadius(12)
                        .transition(.opacity)
                    }
                }

                Spacer().frame(height: 24)

                VStack(spacing: 12) {
                    Button {
                        isLoading = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            isLoading = false; dismiss()
                        }
                    } label: {
                        HStack(spacing: 8) {
                            if isLoading { ProgressView().tint(.white) }
                            else { Text("📣"); Text("Post Impact Update").font(.system(size: 16, weight: .semibold)) }
                        }
                        .foregroundColor(.white).frame(maxWidth: .infinity).frame(height: 54)
                        .background(Color(hex: "#1565C0")).cornerRadius(14)
                    }
                    GTButton(title: "Preview Update", style: .secondary) {}
                }

                Spacer().frame(height: 40)
            }
            .padding(.horizontal, 24)
        }
        .background(Color.white)
        .navigationBarHidden(true)
        .animation(.easeInOut(duration: 0.2), value: notifyDonors)
    }
}

#Preview { UpdateImpactView(campaign: Cause.samples[0]) }
