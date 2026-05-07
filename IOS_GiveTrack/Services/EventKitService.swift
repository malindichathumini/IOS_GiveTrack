import EventKit
import Foundation
import UIKit

// MARK: - EventKit Service
final class EventKitService {

    static let shared = EventKitService()
    private init() {}

    private let store    = EKEventStore()
    private let calTitle = "GiveTrack Donations"

    // MARK: - Request calendar access
    func requestAccess() async -> Bool {
        let status = EKEventStore.authorizationStatus(for: .event)
        
        print("📅 Calendar authorization status: \(status.rawValue)")
        
        switch status {
        case .fullAccess, .writeOnly:
            print("✅ Calendar access already granted")
            return true
            
        case .notDetermined:
            print("⚠️ Calendar access not determined, requesting...")
            do {
                if #available(iOS 17.0, *) {
                    let granted = try await store.requestFullAccessToEvents()
                    print(granted ? "✅ Calendar access granted!" : "❌ Calendar access denied")
                    return granted
                } else {
                    let granted = try await store.requestAccess(to: .event)
                    print(granted ? "✅ Calendar access granted!" : "❌ Calendar access denied")
                    return granted
                }
            } catch {
                print("❌ Calendar access error: \(error)")
                return false
            }
            
        case .denied, .restricted:
            print("❌ Calendar access denied or restricted")
            return false
            
        @unknown default:
            print("❌ Unknown calendar authorization status")
            return false
        }
    }

    // MARK: - Get or create GiveTrack calendar
    private func getOrCreateCalendar() -> EKCalendar? {
        // Check if GiveTrack calendar exists
        if let existing = store.calendars(for: .event)
            .first(where: { $0.title == calTitle }) {
            return existing
        }
        // Create new
        let calendar      = EKCalendar(for: .event, eventStore: store)
        calendar.title    = calTitle
        calendar.cgColor  = UIColor(red: 0.18, green: 0.49, blue: 0.20, alpha: 1).cgColor
        
        // Get the default source
        if let defaultSource = store.defaultCalendarForNewEvents?.source {
            calendar.source = defaultSource
        } else if let localSource = store.sources.first(where: { $0.sourceType == .local }) {
            calendar.source = localSource
        } else {
            print("❌ No calendar source found")
            return nil
        }
        
        do {
            try store.saveCalendar(calendar, commit: true)
            print("✅ Created GiveTrack calendar")
            return calendar
        } catch {
            print("❌ Calendar create error: \(error)")
            return nil
        }
    }

    // MARK: - Add scheduled donation to calendar
    func addDonationEvent(donation: ScheduledDonation) async -> String? {
        let granted = await requestAccess()
        
        guard granted else {
            print("❌ Cannot add event: Calendar access not granted")
            return nil
        }
        
        guard let calendar = getOrCreateCalendar() else {
            print("❌ Cannot add event: Failed to get/create calendar")
            return nil
        }

        let event       = EKEvent(eventStore: store)
        event.title     = "💝 GiveTrack: $\(Int(donation.amount)) → \(donation.causeTitle)"
        event.notes     = """
        Scheduled donation via GiveTrack app
        Amount: $\(donation.amount)
        Cause: \(donation.causeTitle)
        Type: \(donation.recurringLabel)
        
        Thank you for making a difference!
        """
        event.startDate = donation.scheduledDate
        event.endDate   = donation.scheduledDate.addingTimeInterval(3600)
        event.calendar  = calendar
        
        // Add alarm 1 day before
        let alarm = EKAlarm(relativeOffset: -86400)
        event.addAlarm(alarm)
        
        // Add second alarm 1 hour before
        let secondAlarm = EKAlarm(relativeOffset: -3600)
        event.addAlarm(secondAlarm)

        if donation.isRecurring {
            let rule = EKRecurrenceRule(
                recurrenceWith: .monthly,
                interval: 1,
                end: nil
            )
            event.addRecurrenceRule(rule)
        }

        do {
            try store.save(event, span: .thisEvent)
            print("✅ Added to calendar: \(event.title ?? "Donation") on \(donation.scheduledDate)")
            return event.eventIdentifier
        } catch {
            print("❌ Event save error: \(error)")
            return nil
        }
    }

    // MARK: - Remove event
    func removeEvent(identifier: String) {
        guard let event = store.event(withIdentifier: identifier) else {
            print("⚠️ Event not found with identifier: \(identifier)")
            return
        }
        do {
            try store.remove(event, span: .futureEvents)
            print("✅ Removed from calendar: \(event.title ?? "Event")")
        } catch {
            print("❌ Failed to remove event: \(error)")
        }
    }
    
    // MARK: - Check if calendar access is granted
    func isCalendarAccessGranted() -> Bool {
        let status = EKEventStore.authorizationStatus(for: .event)
        return status == .fullAccess || status == .writeOnly
    }
    
    // MARK: - Open settings
    func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
    
    // MARK: - QUICK TEST: Simple test to verify EventKit works
    func quickTest() async {
        print("🧪 Running quick EventKit test...")
        
        let granted = await requestAccess()
        guard granted else {
            print("❌ No access - test failed")
            return
        }
        
        let event = EKEvent(eventStore: store)
        event.title = "🧪 TEST: GiveTrack is Working!"
        event.startDate = Date().addingTimeInterval(60)
        event.endDate = Date().addingTimeInterval(3600)
        event.calendar = store.defaultCalendarForNewEvents
        
        do {
            try store.save(event, span: .thisEvent)
            print("✅✅✅ SUCCESS! Event saved to calendar!")
            print("📅 Open Calendar app in 1 minute")
        } catch {
            print("❌ Failed: \(error)")
        }
    }
}
