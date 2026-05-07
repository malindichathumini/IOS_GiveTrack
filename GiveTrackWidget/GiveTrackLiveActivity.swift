import ActivityKit
import WidgetKit
import SwiftUI

struct GiveTrackLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(
            for: GiveTrackActivityAttributes.self
        ) { context in
            LockScreenView(context: context)
                .activityBackgroundTint(Color.black)
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        Text(context.attributes.causeEmoji)
                            .font(.system(size: 18))
                        VStack(alignment: .leading, spacing: 1) {
                            Text("GiveTrack")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.white)
                            Text(context.state.causeTitle)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }
                    }
                }

                DynamicIslandExpandedRegion(.trailing) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 6, height: 6)
                        Text("LIVE")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.red)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.red.opacity(0.15))
                    .cornerRadius(10)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        HStack {
                            Text("$\(Int(context.state.raisedAmount)) / $\(Int(context.state.goalAmount))")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Color(red: 0.18, green: 0.49, blue: 0.20))
                            Spacer()
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.white.opacity(0.2))
                                    .frame(height: 6)
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color(red: 0.18, green: 0.49, blue: 0.20))
                                    .frame(
                                        width: geo.size.width * min(context.state.percentFunded, 1.0),
                                        height: 6
                                    )
                            }
                        }
                        .frame(height: 6)
                    }
                    .padding(.horizontal, 4)
                    .padding(.bottom, 8)
                }

            } compactLeading: {
                HStack(spacing: 3) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.green)
                        .font(.system(size: 10))
                    Text("GiveTrack")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.white)
                }
            } compactTrailing: {
                Text("\(Int(context.state.percentFunded * 100))%")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color(red: 0.18, green: 0.49, blue: 0.20))
            } minimal: {
                Image(systemName: "heart.fill")
                    .foregroundColor(.green)
                    .font(.system(size: 12))
            }
        }
    }
}

// MARK: - Lock Screen View
private struct LockScreenView: View {
    let context: ActivityViewContext<GiveTrackActivityAttributes>
    private let green = Color(red: 0.18, green: 0.49, blue: 0.20)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                HStack(spacing: 6) {
                    Text(context.attributes.causeEmoji)
                        .font(.system(size: 18))
                    Text("GiveTrack")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                }
                Spacer()
                HStack(spacing: 4) {
                    Circle().fill(Color.red).frame(width: 6, height: 6)
                    Text("LIVE")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.red)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color.red.opacity(0.15))
                .cornerRadius(8)
            }

            Text(context.state.causeTitle)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            HStack {
                Text("$\(Int(context.state.raisedAmount)) raised")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(green)
                Spacer()
                HStack(spacing: 4) {
                    Text("⏰").font(.system(size: 12))
                    Text("\(context.state.hoursLeft)h left")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(green)
                        .frame(
                            width: geo.size.width * min(context.state.percentFunded, 1.0),
                            height: 6
                        )
                }
            }
            .frame(height: 6)

            HStack {
                Text("\(Int(context.state.percentFunded * 100))% funded")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.7))
                Spacer()
                Text("Goal: $\(Int(context.state.goalAmount))")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding(16)
    }
}
