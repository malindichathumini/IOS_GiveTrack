import SwiftUI

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authVM: AuthViewModel
    
    @State private var fullName: String
    @State private var phoneNumber: String
    @State private var isLoading = false
    @State private var showSaveAlert = false
    @State private var alertMessage = ""
    
    init() {
        let currentUser = AuthViewModel().currentUser
        _fullName = State(initialValue: currentUser?.fullName ?? "")
        _phoneNumber = State(initialValue: currentUser?.phoneNumber ?? "")
    }
    
    var body: some View {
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
                Text("Edit Profile")
                    .font(.system(size: 20, weight: .bold))
                Spacer()
                Button {
                    saveChanges()
                } label: {
                    Text("Save")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppTheme.primary)
                }
                .disabled(isLoading || !hasChanges)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 14)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Avatar section
                    VStack(spacing: 12) {
                        Circle()
                            .fill(Color(hex: "#E8F5E9"))
                            .frame(width: 100, height: 100)
                            .overlay(
                                Text("🧑")
                                    .font(.system(size: 50))
                            )
                        Button("Change Photo") {
                            // Photo picker
                        }
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppTheme.primary)
                    }
                    .padding(.top, 20)
                    
                    // Form fields
                    VStack(spacing: 16) {
                        // Full Name
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Full Name")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            TextField("Enter your full name", text: $fullName)
                                .font(.system(size: 16))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(.systemGray4), lineWidth: 1)
                                )
                        }
                        
                        // Email (disabled)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email Address")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            TextField("Email", text: .constant(authVM.currentUser?.email ?? ""))
                                .font(.system(size: 16))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color(.systemGray6))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(.systemGray4), lineWidth: 1)
                                )
                                .disabled(true)
                                .foregroundColor(.gray)
                        }
                        
                        // Phone Number
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Phone Number")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            TextField("Enter your phone number", text: $phoneNumber)
                                .font(.system(size: 16))
                                .keyboardType(.phonePad)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(.systemGray4), lineWidth: 1)
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .background(AppTheme.background)
        .navigationBarHidden(true)
        .alert("Profile Updated", isPresented: $showSaveAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text(alertMessage)
        }
    }
    
    private var hasChanges: Bool {
        fullName != (authVM.currentUser?.fullName ?? "") ||
        phoneNumber != (authVM.currentUser?.phoneNumber ?? "")
    }
    
    private func saveChanges() {
        isLoading = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            authVM.currentUser?.fullName = fullName
            authVM.currentUser?.phoneNumber = phoneNumber
            
            isLoading = false
            alertMessage = "Your profile has been updated successfully!"
            showSaveAlert = true
        }
    }
}

#Preview {
    EditProfileView()
        .environmentObject(AuthViewModel())
}
