import ActivityKit
import Foundation

public struct GiveTrackActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var causeTitle: String
        public var raisedAmount: Double
        public var goalAmount: Double
        public var hoursLeft: Int
        public var percentFunded: Double

        public init(
            causeTitle: String,
            raisedAmount: Double,
            goalAmount: Double,
            hoursLeft: Int,
            percentFunded: Double
        ) {
            self.causeTitle    = causeTitle
            self.raisedAmount  = raisedAmount
            self.goalAmount    = goalAmount
            self.hoursLeft     = hoursLeft
            self.percentFunded = percentFunded
        }
    }

    public var causeEmoji: String

    public init(causeEmoji: String) {
        self.causeEmoji = causeEmoji
    }
}
