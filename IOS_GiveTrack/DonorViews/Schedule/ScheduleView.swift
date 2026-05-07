import SwiftUI
import FirebaseAuth
import Combine
import EventKit
import FirebaseFirestore
import UserNotifications

struct ScheduleView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ScheduleViewModel()
    
    @State private var currentMonth = Date()
    @State private var selectedDay: Int? = nil
    @State private var showingAddSchedule = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var alertTitle = ""
    
    private let calendar = Calendar.current
    private var monthTitle: String {
        let f = DateFormatter(); f.dateFormat = "MMMM yyyy"
        return f.string(from: currentMonth)
    }
    
    private var donationDays: Set<Int> {
        Set(viewModel.scheduledDonations.map {
            calendar.component(.day, from: $0.scheduledDate)
        })
    }
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Schedule")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Button {
                    showingAddSchedule = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(width: 40, height: 40)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 14)
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Text(monthTitle)
                            .font(.system(size: 20, weight: .bold))
                        Spacer()
                        Button {
                            currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
                        } label: {
                            Image(systemName: "chevron.left")
                                .frame(width: 36, height: 36)
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                        }
                        Button {
                            currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
                        } label: {
                            Image(systemName: "chevron.right")
                                .frame(width: 36, height: 36)
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                        }
                    }
                    .foregroundColor(AppTheme.textPrimary)
                    
                    CalendarGrid(
                        month: currentMonth,
                        donationDays: donationDays,
                        selectedDay: $selectedDay
                    )
                    .padding(.bottom, 8)
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Upcoming Donations")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                        
                        if viewModel.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else if viewModel.scheduledDonations.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "calendar.badge.clock")
                                    .font(.system(size: 50))
                                    .foregroundColor(AppTheme.textSecondary)
                                Text("No scheduled donations yet")
                                    .font(.system(size: 14))
                                    .foregroundColor(AppTheme.textSecondary)
                                Text("Tap the + button to add one")
                                    .font(.system(size: 12))
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            ForEach(viewModel.scheduledDonations) { item in
                                ScheduleCard(item: item)
                            }
                        }
                    }
                    
                    if let next = viewModel.nextDonation {
                        HStack(spacing: 10) {
                            Text("📅").font(.system(size: 20))
                            Text("Next donation in \(viewModel.nextDonationDays) days — $\(Int(next.amount)) to \(next.causeTitle)")
                                .font(.system(size: 13))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    
                    Button(action: {
                        Task {
                            await viewModel.syncWithCalendar()
                        }
                    }) {
                        HStack {
                            if viewModel.isSyncing {
                                ProgressView().tint(.white)
                            } else {
                                Image(systemName: "calendar.badge.plus")
                            }
                            Text(viewModel.isSyncing ? "Syncing..." : "+ Sync with Apple Calendar")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(AppTheme.primary)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(viewModel.isSyncing)
                    
                    Spacer().frame(height: 100)
                }
                .padding(.horizontal, 20)
            }
            .background(AppTheme.background)
            .refreshable {
                viewModel.fetchScheduledDonations()
            }
        }
        .background(AppTheme.background)
        .navigationBarHidden(true)
        .onAppear {
            viewModel.fetchScheduledDonations()
        }
        .sheet(isPresented: $showingAddSchedule) {
            AddScheduleView(onSave: { newDonation in
                Task {
                    await viewModel.addScheduledDonation(newDonation)
                }
            })
        }
        .alert(alertTitle, isPresented: $showingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
}

// MARK: - ViewModel
class ScheduleViewModel: ObservableObject {
    @Published var scheduledDonations: [ScheduledDonation] = []
    @Published var isLoading = false
    @Published var isSyncing = false
    @Published var syncSuccess = false
    @Published var syncError: String?
    
    private let eventKitService = EventKitService.shared
    private let donationService = DonationService.shared
    private var listenerRegistration: ListenerRegistration?
    
    var nextDonation: ScheduledDonation? {
        scheduledDonations
            .filter { $0.scheduledDate > Date() }
            .sorted { $0.scheduledDate < $1.scheduledDate }
            .first
    }
    
    var nextDonationDays: Int {
        guard let next = nextDonation else { return 0 }
        return Calendar.current.dateComponents([.day], from: Date(), to: next.scheduledDate).day ?? 0
    }
    
    func fetchScheduledDonations() {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ No user logged in")
            return
        }
        
        isLoading = true
        
        listenerRegistration = donationService.listenToScheduledDonations(userId: userId) { [weak self] donations in
            DispatchQueue.main.async {
                self?.scheduledDonations = donations
                self?.isLoading = false
                print("✅ Fetched \(donations.count) scheduled donations from Firebase")
            }
        }
    }
    
    private func scheduleLockScreenNotification(for donation: ScheduledDonation) {
        guard donation.scheduledDate > Date() else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "⏰ Donation Reminder"
        content.body = "Your donation of $\(Int(donation.amount)) to \(donation.causeTitle) is scheduled for \(donation.dateLabel)"
        content.sound = .default
        
        let oneDayBefore = Calendar.current.date(byAdding: .day, value: -1, to: donation.scheduledDate) ?? donation.scheduledDate
        
        if oneDayBefore > Date() {
            let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: oneDayBefore)
            let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
            let request = UNNotificationRequest(identifier: "donation_\(donation.id)", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }
    
    func addScheduledDonation(_ donation: ScheduledDonation) async {
        do {
            guard let userId = Auth.auth().currentUser?.uid else {
                await MainActor.run { self.syncError = "User not logged in" }
                return
            }
            
            print("📝 Saving donation to Firebase: \(donation.causeTitle) - $\(donation.amount)")
            
            let donationId = try await donationService.saveScheduledDonation(
                userId: userId,
                causeId: donation.id,
                causeTitle: donation.causeTitle,
                causeEmoji: donation.causeEmoji,
                causeBannerColor: donation.causeBannerColor,
                amount: donation.amount,
                date: donation.scheduledDate,
                isRecurring: donation.isRecurring
            )
            
            print("✅ Donation saved to Firebase with ID: \(donationId)")

            // 🔔 SEND NOTIFICATION (POPUP + NOTIFICATION CENTER)
            await NotificationService.shared.donationScheduled(
                amount: donation.amount,
                causeTitle: donation.causeTitle,
                dateLabel: donation.dateLabel,
                donationId: donationId
            )
            
            scheduleLockScreenNotification(for: donation)

            let granted = await eventKitService.requestAccess()
            
            if granted {
                let eventId = await eventKitService.addDonationEvent(donation: donation)
                if let eventId = eventId {
                    try await donationService.updateCalendarEventId(donationId: donationId, eventId: eventId)
                    print("✅ Event added to Apple Calendar")
                }
            }
            
            await MainActor.run { self.syncSuccess = true }
        } catch {
            print("❌ Error saving donation: \(error)")
            await MainActor.run { self.syncError = error.localizedDescription }
        }
    }
    
    func syncWithCalendar() async {
        await MainActor.run {
            self.isSyncing = true
            self.syncError = nil
        }
        
        let granted = await eventKitService.requestAccess()
        
        if granted {
            for donation in scheduledDonations {
                let eventId = await eventKitService.addDonationEvent(donation: donation)
                if let eventId = eventId {
                    try? await donationService.updateCalendarEventId(donationId: donation.id, eventId: eventId)
                }
            }
            await MainActor.run {
                self.isSyncing = false
                self.syncSuccess = true
            }
        } else {
            await MainActor.run {
                self.isSyncing = false
                self.syncError = "Calendar access denied. Please enable in Settings."
            }
        }
    }
    
    deinit {
        listenerRegistration?.remove()
    }
}

// MARK: - Calendar Grid
private struct CalendarGrid: View {
    let month: Date
    let donationDays: Set<Int>
    @Binding var selectedDay: Int?
    
    private let calendar = Calendar.current
    private let weekdays = ["S","M","T","W","T","F","S"]
    
    private var days: [Int?] {
        var result: [Int?] = []
        let comps = calendar.dateComponents([.year, .month], from: month)
        guard let firstDay = calendar.date(from: comps),
              let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let weekday = calendar.component(.weekday, from: firstDay) - 1
        for _ in 0..<weekday { result.append(nil) }
        for d in range { result.append(d) }
        return result
    }
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                ForEach(weekdays, id: \.self) { w in
                    Text(w).font(.system(size: 12, weight: .medium))
                        .foregroundColor(AppTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }
            let chunks = stride(from: 0, to: days.count, by: 7).map { Array(days[$0..<min($0+7, days.count)]) }
            ForEach(chunks.indices, id: \.self) { i in
                HStack {
                    ForEach(0..<7) { j in
                        if j < chunks[i].count, let day = chunks[i][j] {
                            DayCell(
                                day: day,
                                isSelected: selectedDay == day,
                                hasDonation: donationDays.contains(day),
                                today: calendar.component(.day, from: Date()) == day
                            ) { selectedDay = day }
                        } else {
                            Color.clear.frame(maxWidth: .infinity).frame(height: 36)
                        }
                    }
                }
            }
        }
    }
}

private struct DayCell: View {
    let day: Int
    let isSelected: Bool
    let hasDonation: Bool
    let today: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                Text("\(day)")
                    .font(.system(size: 14, weight: isSelected ? .bold : .regular))
                    .foregroundColor(isSelected ? .white : (today ? AppTheme.primary : AppTheme.textPrimary))
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(isSelected ? AppTheme.primary : (today ? AppTheme.primaryLight : Color.clear))
                    .cornerRadius(8)
                if hasDonation && !isSelected {
                    Circle().fill(AppTheme.primary).frame(width: 6, height: 6).offset(x: -2, y: 2)
                }
            }
        }
    }
}

private struct ScheduleCard: View {
    let item: ScheduledDonation
    
    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: item.causeBannerColor))
                .frame(width: 48, height: 48)
                .overlay(Text(item.causeEmoji).font(.system(size: 22)))
            VStack(alignment: .leading, spacing: 3) {
                Text(item.causeTitle)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                HStack(spacing: 4) {
                    Text("🗓️").font(.system(size: 11))
                    Text("\(item.dateLabel) · \(item.recurringLabel)")
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            Spacer()
            Text("$\(Int(item.amount))")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppTheme.primary)
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.04), radius: 6)
    }
}

// MARK: - Add Schedule View
struct AddScheduleView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var causeTitle = ""
    @State private var causeEmoji = "💝"
    @State private var amount = ""
    @State private var selectedDate = Date()
    @State private var selectedTime = Date()
    @State private var isRecurring = false
    @State private var selectedColor = "#4CAF50"
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isSaving = false
    
    let onSave: (ScheduledDonation) -> Void
    
    let colors = ["#4CAF50", "#2196F3", "#FF9800", "#E91E63", "#9C27B0"]
    let emojis = ["💝", "🌊", "🌳", "📚", "🏥", "🐾", "🍎", "⚡"]
    
    var finalDateTime: Date {
        let calendar = Calendar.current
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: selectedDate)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: selectedTime)
        
        var combined = DateComponents()
        combined.year = dateComponents.year
        combined.month = dateComponents.month
        combined.day = dateComponents.day
        combined.hour = timeComponents.hour
        combined.minute = timeComponents.minute
        
        return calendar.date(from: combined) ?? selectedDate
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Cause Details") {
                    HStack {
                        Menu {
                            ForEach(emojis, id: \.self) { emoji in
                                Button(emoji) { causeEmoji = emoji }
                            }
                        } label: {
                            Text(causeEmoji)
                                .font(.system(size: 30))
                                .frame(width: 50, height: 50)
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                        }
                        
                        TextField("Cause Name", text: $causeTitle)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    HStack {
                        Text("Banner Color")
                        Spacer()
                        ForEach(colors, id: \.self) { color in
                            Circle()
                                .fill(Color(hex: color))
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Circle()
                                        .stroke(selectedColor == color ? Color.black : Color.clear, lineWidth: 2)
                                )
                                .onTapGesture {
                                    selectedColor = color
                                }
                        }
                    }
                }
                
                Section("Donation Details") {
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                    
                    DatePicker("Date", selection: $selectedDate, in: Date()..., displayedComponents: .date)
                    
                    DatePicker("Time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                    
                    HStack {
                        Text("Scheduled for:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(finalDateTime, format: .dateTime.day().month().hour().minute())
                            .font(.caption.bold())
                            .foregroundColor(AppTheme.primary)
                    }
                    .padding(.top, 8)
                    
                    Toggle("Monthly Recurring", isOn: $isRecurring)
                }
                
                Section {
                    Button(action: {
                        guard !causeTitle.isEmpty else {
                            alertMessage = "Please enter a cause name"
                            showingAlert = true
                            return
                        }
                        guard let amountValue = Double(amount), amountValue > 0 else {
                            alertMessage = "Please enter a valid amount"
                            showingAlert = true
                            return
                        }
                        
                        guard finalDateTime > Date() else {
                            alertMessage = "Please select a future date and time (at least 2 minutes from now)"
                            showingAlert = true
                            return
                        }
                        
                        isSaving = true
                        
                        let formatter = DateFormatter()
                        formatter.dateFormat = "MMM d, h:mm a"
                        let dateTimeLabel = formatter.string(from: finalDateTime)
                        
                        let donation = ScheduledDonation(
                            id: UUID().uuidString,
                            causeTitle: causeTitle,
                            causeEmoji: causeEmoji,
                            causeBannerColor: selectedColor,
                            amount: amountValue,
                            dateLabel: dateTimeLabel,
                            scheduledDate: finalDateTime,
                            isRecurring: isRecurring,
                            recurringLabel: isRecurring ? "Monthly recurring" : "One-time"
                        )
                        onSave(donation)
                        dismiss()
                    }) {
                        HStack {
                            if isSaving {
                                ProgressView()
                                    .tint(.white)
                            }
                            Text("Save to Calendar")
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(AppTheme.primary)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(causeTitle.isEmpty || amount.isEmpty || isSaving)
                }
            }
            .navigationTitle("New Schedule")
            .navigationBarItems(trailing: Button("Cancel") { dismiss() })
            .alert("Error", isPresented: $showingAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
}

#Preview { ScheduleView() }
