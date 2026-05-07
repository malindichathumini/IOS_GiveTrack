import SwiftUI
import EventKit  // ← ADD THIS LINE

struct CauseDetailView: View {
    let cause: Cause
    @State private var isWishlisted = false
    @State private var navigateToDonate = false
    @State private var showingScheduleAlert = false
    @State private var scheduleMessage = ""
    @State private var isScheduling = false
    @State private var testResultMessage = ""
    @State private var showingTestAlert = false
    @Environment(\.dismiss) private var dismiss

    // Quick impact tiles shown at top
    var quickImpacts: [DonationImpact] {
        Array(cause.donationImpacts.prefix(3))
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // ── Green banner ─────────────────────────────────────
                    ZStack(alignment: .top) {
                        AppTheme.primary
                            .frame(height: 180)

                        // Nav buttons
                        HStack {
                            Button { dismiss() } label: {
                                Image(systemName: "arrow.left")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.black)
                                    .frame(width: 40, height: 40)
                                    .background(Color.white)
                                    .cornerRadius(10)
                            }
                            Spacer()
                            Button {
                                withAnimation(.spring(response: 0.3)) {
                                    isWishlisted.toggle()
                                }
                            } label: {
                                Image(systemName: isWishlisted ? "heart.fill" : "heart")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(isWishlisted ? .red : .black)
                                    .frame(width: 40, height: 40)
                                    .background(Color.white)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                        // Category emoji
                        Text(cause.categoryEmoji)
                            .font(.system(size: 64))
                            .offset(y: 60)
                    }

                    // ── White content ────────────────────────────────────
                    VStack(alignment: .leading, spacing: 20) {
                        Spacer().frame(height: 24)

                        // Title + status
                        HStack(alignment: .top) {
                            Text(cause.title)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer()
                            StatusBadge(status: cause.status)
                        }

                        // Organisation + location
                        Text("By \(cause.organisation) · 🌍 \(cause.location)")
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textSecondary)

                        // Stats row
                        HStack(spacing: 0) {
                            StatItem(value: "$\(Int(cause.raisedAmount).formatted())",
                                     label: "Raised",
                                     valueColor: AppTheme.primary)
                            Divider().frame(height: 36)
                            StatItem(value: "$\(Int(cause.goalAmount).formatted())",
                                     label: "Goal",
                                     valueColor: AppTheme.textPrimary)
                            Divider().frame(height: 36)
                            StatItem(value: "\(cause.hoursLeft)h",
                                     label: "Left",
                                     valueColor: AppTheme.textPrimary)
                            Divider().frame(height: 36)
                            StatItem(value: "\(cause.donorCount)",
                                     label: "Donors",
                                     valueColor: AppTheme.textPrimary)
                        }
                        .padding(.vertical, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(14)

                        // Progress bar
                        GTProgressBar(progress: cause.progress, color: AppTheme.primary, height: 8)

                        // About
                        VStack(alignment: .leading, spacing: 8) {
                            Text("About this cause")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                            Text(cause.longDescription)
                                .font(.system(size: 14))
                                .foregroundColor(AppTheme.textSecondary)
                                .lineSpacing(4)
                        }

                        // Donation impact tiles
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Your donation impact")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)

                            HStack(spacing: 10) {
                                ForEach(quickImpacts) { impact in
                                    ImpactTile(amount: impact.amount, description: impact.description)
                                }
                            }
                        }

                        // Amount table
                        VStack(spacing: 0) {
                            // Header
                            HStack {
                                Text("Amount")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(AppTheme.primary)
                                    .frame(width: 70, alignment: .leading)
                                Text("What it achieves")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(AppTheme.textPrimary)
                                Spacer()
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)

                            ForEach(cause.donationImpacts) { impact in
                                HStack(spacing: 0) {
                                    Text("$\(Int(impact.amount))")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(AppTheme.primary)
                                        .frame(width: 70, alignment: .leading)
                                    Text(impact.description)
                                        .font(.system(size: 14))
                                        .foregroundColor(AppTheme.textPrimary)
                                    Spacer()
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                Divider().padding(.horizontal, 14)
                            }
                        }
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)

                        Spacer().frame(height: 8)

                        // CTA buttons
                        VStack(spacing: 12) {
                            NavigationLink(destination: DonateFlowView(cause: cause)) {
                                Text("Donate to this Cause →")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(AppTheme.primary)
                                    .cornerRadius(14)
                            }

                            // Schedule button
                            Button {
                                testCalendarAndSchedule()
                            } label: {
                                HStack(spacing: 8) {
                                    if isScheduling {
                                        ProgressView()
                                            .scaleEffect(0.8)
                                    }
                                    Text(isScheduling ? "Checking Calendar..." : "Schedule a Donation")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(AppTheme.primary)
                                    Text("🗓️")
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(AppTheme.primary, lineWidth: 1.5)
                                )
                            }
                            .disabled(isScheduling)
                            
                            // ✅ TEST BUTTON - Orange
                            Button {
                                testSaveEventToCalendar()
                            } label: {
                                HStack(spacing: 8) {
                                    Text("🧪 TEST: Add Test Event to Calendar")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(Color.orange)
                                .cornerRadius(14)
                            }
                        }

                        Spacer().frame(height: 40)
                    }
                    .padding(.horizontal, 20)
                    .background(Color.white)
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarHidden(true)
            .background(Color.white)
        }
        .alert("Calendar", isPresented: $showingScheduleAlert) {
            Button("OK", role: .cancel) { }
            if scheduleMessage.contains("Settings") {
                Button("Open Settings") {
                    EventKitService.shared.openSettings()
                }
            }
        } message: {
            Text(scheduleMessage)
        }
        .alert("Test Result", isPresented: $showingTestAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(testResultMessage)
        }
    }
    
    // MARK: - Calendar Test Function
    func testCalendarAndSchedule() {
        Task {
            await MainActor.run {
                isScheduling = true
            }
            
            // First, check if we can access calendar
            let granted = await EventKitService.shared.requestAccess()
            
            await MainActor.run {
                if granted {
                    // Calendar works! Show success and proceed to schedule
                    scheduleMessage = "✅ Calendar access granted!\n\nYou can now schedule donations. The scheduling screen will open."
                    showingScheduleAlert = true
                    isScheduling = false
                    
                    // Navigate to ScheduleView after a short delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        print("✅ Calendar is WORKING! Ready to schedule donations for: \(cause.title)")
                    }
                } else {
                    // Calendar access denied
                    scheduleMessage = "❌ Calendar access denied.\n\nPlease go to Settings → Privacy & Security → Calendars and enable access for GiveTrack."
                    showingScheduleAlert = true
                    isScheduling = false
                }
            }
        }
    }
    
    // MARK: - TEST: Save a test event to calendar
    func testSaveEventToCalendar() {
        Task {
            print("🧪 TEST: Starting calendar test...")
            
            let granted = await EventKitService.shared.requestAccess()
            
            await MainActor.run {
                if !granted {
                    testResultMessage = "❌ Calendar access denied.\n\nPlease go to Settings → Privacy & Security → Calendars and enable access."
                    showingTestAlert = true
                    print("❌ TEST FAILED: No calendar access")
                    return
                }
            }
            
            // Create a test event
            let eventStore = EKEventStore()
            let event = EKEvent(eventStore: eventStore)
            event.title = "🧪 GiveTrack Test Event - \(Date())"
            event.notes = "If you see this, EventKit is working correctly!"
            event.startDate = Date().addingTimeInterval(60) // 1 minute from now
            event.endDate = Date().addingTimeInterval(3600) // 1 hour from now
            event.calendar = eventStore.defaultCalendarForNewEvents
            
            do {
                try eventStore.save(event, span: .thisEvent, commit: true)
                print("✅✅✅ TEST PASSED! Event saved successfully!")
                print("📅 Open your Calendar app to see: \(event.title)")
                
                await MainActor.run {
                    testResultMessage = "✅✅✅ TEST PASSED!\n\nEvent saved successfully!\n\nOpen your Calendar app in 1 minute to see:\n\(event.title)"
                    showingTestAlert = true
                }
            } catch {
                print("❌ TEST FAILED: \(error.localizedDescription)")
                await MainActor.run {
                    testResultMessage = "❌ TEST FAILED:\n\(error.localizedDescription)"
                    showingTestAlert = true
                }
            }
        }
    }
}

// MARK: - Stat Item
private struct StatItem: View {
    let value: String
    let label: String
    var valueColor: Color = AppTheme.textPrimary

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(valueColor)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Impact Tile
private struct ImpactTile: View {
    let amount: Double
    let description: String

    var body: some View {
        VStack(spacing: 6) {
            Text("$\(Int(amount))")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppTheme.primary)
            Text(description)
                .font(.system(size: 11))
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(AppTheme.primaryLight)
        .cornerRadius(12)
    }
}

#Preview {
    CauseDetailView(cause: Cause.samples[0])
}
