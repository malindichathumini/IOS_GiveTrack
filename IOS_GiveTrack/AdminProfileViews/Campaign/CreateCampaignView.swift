import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct CreateCampaignView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var selectedCategory = "People"
    @State private var goal = ""
    @State private var deadline = Date()
    @State private var showDatePicker = false
    @State private var selectedLocation = "Colombo"
    @State private var descriptionText = ""
    @State private var impact10 = ""
    @State private var impact25 = ""
    @State private var impact100 = ""
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""

    let categories = ["People", "Planet", "Community"]
    
    // MARK: - All 25 Sri Lankan Districts
    let sriLankaDistricts = [
        "Colombo", "Gampaha", "Kalutara",
        "Kandy", "Matale", "Nuwara Eliya",
        "Galle", "Matara", "Hambantota",
        "Jaffna", "Kilinochchi", "Mannar", "Vavuniya", "Mullaitivu",
        "Trincomalee", "Batticaloa", "Ampara",
        "Kurunegala", "Puttalam",
        "Anuradhapura", "Polonnaruwa",
        "Badulla", "Monaragala",
        "Ratnapura", "Kegalle"
    ]
    
    private let db = Firestore.firestore()

    private var deadlineLabel: String {
        let f = DateFormatter(); f.dateFormat = "MMM d, yyyy"
        return f.string(from: deadline)
    }
    
    private var isFormValid: Bool {
        !name.isEmpty && !goal.isEmpty && !selectedLocation.isEmpty && !descriptionText.isEmpty
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                // Nav
                HStack(spacing: 12) {
                    Button { dismiss() } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppTheme.primary)
                            .frame(width: 40, height: 40)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                    }
                    Text("Create Campaign")
                        .font(.system(size: 20, weight: .bold))
                }
                .padding(.top, 16).padding(.bottom, 24)

                VStack(spacing: 16) {
                    // Campaign name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Campaign Name *")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        TextField("e.g. Clean Water Initiative", text: $name)
                            .font(.system(size: 16))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                    }

                    // Category
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category *")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        HStack(spacing: 12) {
                            ForEach(categories, id: \.self) { cat in
                                Button {
                                    selectedCategory = cat
                                } label: {
                                    Text(cat)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(selectedCategory == cat ? .white : AppTheme.textPrimary)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                        .background(selectedCategory == cat ? AppTheme.primary : Color(.systemGray6))
                                        .cornerRadius(20)
                                }
                            }
                        }
                    }

                    // Funding Goal
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Funding Goal ($) *")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        TextField("20000", text: $goal)
                            .font(.system(size: 16))
                            .keyboardType(.decimalPad)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                    }

                    // Deadline
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Deadline *")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Button { showDatePicker.toggle() } label: {
                            HStack {
                                Text("📅")
                                    .font(.system(size: 16))
                                Text(deadlineLabel)
                                    .font(.system(size: 15))
                                    .foregroundColor(AppTheme.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                            .padding(14)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        }
                        if showDatePicker {
                            DatePicker("", selection: $deadline, displayedComponents: .date)
                                .datePickerStyle(.graphical)
                                .tint(AppTheme.primary)
                        }
                    }

                    // Location - MENU (visible districts)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Location *")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)

                        Menu {
                            ForEach(sriLankaDistricts, id: \.self) { district in
                                Button {
                                    selectedLocation = district
                                } label: {
                                    Label(district, systemImage: "mappin.circle.fill")
                                }
                            }
                        } label: {
                            HStack {
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundColor(AppTheme.primary)
                                    .font(.system(size: 16))
                                Text(selectedLocation)
                                    .font(.system(size: 15))
                                    .foregroundColor(AppTheme.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                        }

                        Text("📍 \(selectedLocation), Sri Lanka")
                            .font(.caption)
                            .foregroundColor(AppTheme.primary)
                            .padding(.top, 4)
                    }

                    // Description
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description *")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        TextEditor(text: $descriptionText)
                            .font(.system(size: 15))
                            .frame(height: 100)
                            .padding(10)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }

                    // Impact metrics
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Impact metrics per $10")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        TextField("1 week clean water for 1 person", text: $impact10)
                            .font(.system(size: 16))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Impact metrics per $25")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        TextField("1 family water for 1 month", text: $impact25)
                            .font(.system(size: 16))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Impact metrics per $100")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        TextField("Village water system component", text: $impact100)
                            .font(.system(size: 16))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                    }

                    Text("* Required fields. Campaign will be reviewed before publishing.")
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textSecondary)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }

                Spacer().frame(height: 24)

                VStack(spacing: 12) {
                    Button {
                        publishCampaign()
                    } label: {
                        HStack(spacing: 8) {
                            if isLoading {
                                ProgressView().tint(.white)
                            }
                            Text("Publish Campaign")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(isFormValid ? AppTheme.primary : Color.gray)
                        .cornerRadius(14)
                    }
                    .disabled(!isFormValid || isLoading)

                    Button(action: {
                        dismiss()
                    }) {
                        Text("Cancel")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppTheme.primary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.white)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(AppTheme.primary, lineWidth: 1)
                            )
                    }
                }

                Spacer().frame(height: 40)
            }
            .padding(.horizontal, 24)
        }
        .background(Color.white)
        .navigationBarHidden(true)
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Publish Campaign to Firebase
    private func publishCampaign() {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "You must be logged in to create a campaign"
            showError = true
            return
        }
        
        guard isFormValid else {
            errorMessage = "Please fill all required fields"
            showError = true
            return
        }
        
        isLoading = true
        
        let goalAmount = Double(goal) ?? 0
        let campaignId = UUID().uuidString
        let fullLocation = "\(selectedLocation), Sri Lanka"
        
        let categoryEmoji: String
        let bannerColor: String
        switch selectedCategory {
        case "People":
            categoryEmoji = "👥"
            bannerColor = "#E3F2FD"
        case "Planet":
            categoryEmoji = "🌿"
            bannerColor = "#E8F5E9"
        case "Community":
            categoryEmoji = "🏘️"
            bannerColor = "#EDE7F6"
        default:
            categoryEmoji = "🎯"
            bannerColor = "#E8F5E9"
        }
        
        let donationImpacts: [[String: Any]] = [
            ["id": UUID().uuidString, "amount": 10, "description": impact10.isEmpty ? "Help provide basic needs" : impact10],
            ["id": UUID().uuidString, "amount": 25, "description": impact25.isEmpty ? "Make a significant impact" : impact25],
            ["id": UUID().uuidString, "amount": 100, "description": impact100.isEmpty ? "Transform lives" : impact100]
        ]
        
        let hoursLeft = Calendar.current.dateComponents([.hour], from: Date(), to: deadline).hour ?? 720
        
        let campaignData: [String: Any] = [
            "id": campaignId,
            "title": name,
            "description": descriptionText,
            "longDescription": descriptionText,
            "category": selectedCategory,
            "categoryEmoji": categoryEmoji,
            "bannerColor": bannerColor,
            "goalAmount": goalAmount,
            "raisedAmount": 0,
            "donorCount": 0,
            "location": fullLocation,
            "organisation": "GiveTrack",
            "status": "active",
            "hoursLeft": max(hoursLeft, 1),
            "donationImpacts": donationImpacts,
            "createdBy": userId,
            "createdAt": Timestamp(date: Date()),
            "deadline": Timestamp(date: deadline)
        ]
        
        print("📝 Saving campaign to Firebase...")
        print("   Title: \(name)")
        print("   Location: \(fullLocation)")
        
        db.collection("causes").document(campaignId).setData(campaignData) { error in
            self.isLoading = false
            
            if let error = error {
                self.errorMessage = "Failed to save: \(error.localizedDescription)"
                self.showError = true
                print("❌ Error saving campaign: \(error)")
            } else {
                print("✅ Campaign saved successfully to Firebase!")
                self.dismiss()
            }
        }
    }
}

#Preview { CreateCampaignView() }
