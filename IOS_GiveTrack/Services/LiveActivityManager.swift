import ActivityKit
import Foundation

final class LiveActivityManager {

    static let shared = LiveActivityManager()
    private init() {}

    private var currentActivity: Activity<GiveTrackActivityAttributes>?

    // MARK: - Start Live Activity
    func startActivity(
        causeTitle: String,
        causeEmoji: String,
        raisedAmount: Double,
        goalAmount: Double,
        hoursLeft: Int
    ) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("⚠️ Live Activities not enabled on this device")
            return
        }

        // End any existing activity first
        Task { await endAllActivities() }

        let attributes = GiveTrackActivityAttributes(causeEmoji: causeEmoji)
        let state = GiveTrackActivityAttributes.ContentState(
            causeTitle:    causeTitle,
            raisedAmount:  raisedAmount,
            goalAmount:    goalAmount,
            hoursLeft:     hoursLeft,
            percentFunded: goalAmount > 0 ? min(raisedAmount / goalAmount, 1.0) : 0
        )

        do {
            currentActivity = try Activity<GiveTrackActivityAttributes>.request(
                attributes:  attributes,
                content:     .init(state: state, staleDate: nil),
                pushType:    nil
            )
            print("✅ Live Activity started: \(currentActivity?.id ?? "unknown")")
        } catch {
            print("❌ Live Activity failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Update Live Activity
    func updateActivity(
        causeTitle: String,
        raisedAmount: Double,
        goalAmount: Double,
        hoursLeft: Int
    ) {
        guard let activity = currentActivity else { return }

        let newState = GiveTrackActivityAttributes.ContentState(
            causeTitle:    causeTitle,
            raisedAmount:  raisedAmount,
            goalAmount:    goalAmount,
            hoursLeft:     hoursLeft,
            percentFunded: goalAmount > 0 ? min(raisedAmount / goalAmount, 1.0) : 0
        )

        Task {
            await activity.update(.init(state: newState, staleDate: nil))
            print("✅ Live Activity updated")
        }
    }

    // MARK: - End Live Activity
    func endActivity() {
        guard let activity = currentActivity else { return }
        Task {
            await activity.end(nil, dismissalPolicy: .immediate)
            currentActivity = nil
            print("✅ Live Activity ended")
        }
    }

    // MARK: - End ALL activities (safety cleanup)
    func endAllActivities() async {
        for activity in Activity<GiveTrackActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        currentActivity = nil
    }
}
