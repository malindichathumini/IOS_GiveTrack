import WidgetKit
import SwiftUI

// MARK: - App Group
private let appGroup = "group.com.nibm.IOS-GiveTrack"

// MARK: - Entry
struct GiveTrackEntry: TimelineEntry {
    let date: Date
    let totalDonated: Double
    let meals: Int
    let trees: Int
    let lives: Int
    let causes: Int
    let nextDonationDays: Int?
    let monthLabel: String
    let monthProgress: Double

    static var placeholder: GiveTrackEntry {
        GiveTrackEntry(
            date:             Date(),
            totalDonated:     1240,
            meals:            620,
            trees:            18,
            lives:            248,
            causes:           12,
            nextDonationDays: 2,
            monthLabel:       "March 2025",
            monthProgress:    0.65
        )
    }

    static func load() -> GiveTrackEntry {
        let d = UserDefaults(suiteName: appGroup)
        let total = d?.double(forKey: "totalDonated") ?? 0
        print("🟢🟢🟢 WIDGET LOAD - App Group: \(appGroup)")
        print("🟢🟢🟢 WIDGET LOAD - Total Donated: \(total)")
        
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return GiveTrackEntry(
            date:             Date(),
            totalDonated:     total,
            meals:            d?.integer(forKey: "meals")           ?? 0,
            trees:            d?.integer(forKey: "trees")           ?? 0,
            lives:            d?.integer(forKey: "lives")           ?? 0,
            causes:           d?.integer(forKey: "causes")          ?? 0,
            nextDonationDays: d?.object(forKey: "nextDonationDays") as? Int,
            monthLabel:       d?.string(forKey: "monthLabel")       ?? f.string(from: Date()),
            monthProgress:    d?.double(forKey: "progress")         ?? 0
        )
    }
}

// MARK: - Provider
struct GiveTrackProvider: TimelineProvider {
    func placeholder(in context: Context) -> GiveTrackEntry { .placeholder }

    func getSnapshot(in context: Context,
                     completion: @escaping (GiveTrackEntry) -> Void) {
        completion(context.isPreview ? .placeholder : .load())
    }

    func getTimeline(in context: Context,
                     completion: @escaping (Timeline<GiveTrackEntry>) -> Void) {
        let entry    = GiveTrackEntry.load()
        let nextDate = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
        completion(Timeline(entries: [entry], policy: .after(nextDate)))
    }
}

// MARK: - Entry View
struct GiveTrackWidgetEntryView: View {
    let entry: GiveTrackEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:  SmallWidgetView(entry: entry)
        case .systemMedium: MediumWidgetView(entry: entry)
        default:            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Small Widget
struct SmallWidgetView: View {
    let entry: GiveTrackEntry
    private let green = Color(red: 0.18, green: 0.49, blue: 0.20)

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: "heart.fill")
                    .foregroundColor(green)
                    .font(.system(size: 12))
                Text("GiveTrack")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.primary)
            }

            Text("Your impact today")
                .font(.system(size: 11))
                .foregroundColor(.secondary)

            Text(entry.totalDonated > 0 ? "$\(Int(entry.totalDonated))" : "$0")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(green)

            Text("total donated")
                .font(.system(size: 10))
                .foregroundColor(.secondary)

            Spacer()

            HStack(spacing: 8) {
                WidgetSmallStat(value: "\(entry.meals)", label: "Meals")
                WidgetSmallStat(value: "\(entry.trees)", label: "Trees")
            }
        }
        .padding(14)
    }
}

// MARK: - Medium Widget
struct MediumWidgetView: View {
    let entry: GiveTrackEntry
    private let green = Color(red: 0.18, green: 0.49, blue: 0.20)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(green)
                        .font(.system(size: 12))
                    Text("GiveTrack")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.primary)
                }
                Spacer()
                Text(entry.monthLabel)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }

            Text("Your impact this month")
                .font(.system(size: 11))
                .foregroundColor(.secondary)

            HStack(spacing: 10) {
                WidgetMediumStat(
                    value: entry.totalDonated > 0 ? "$\(Int(entry.totalDonated))" : "$0",
                    label: "Donated",
                    isHighlight: true
                )
                WidgetMediumStat(value: "\(entry.lives)",  label: "Lives")
                WidgetMediumStat(value: "\(entry.causes)", label: "Causes")
            }

            if let days = entry.nextDonationDays, days > 0 {
                Text("Next donation in \(days) day\(days == 1 ? "" : "s")")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(.systemGray5))
                        .frame(height: 5)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(green)
                        .frame(
                            width: geo.size.width * min(entry.monthProgress, 1.0),
                            height: 5
                        )
                }
            }
            .frame(height: 5)
        }
        .padding(14)
    }
}

// MARK: - Stat subviews
struct WidgetSmallStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.primary)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct WidgetMediumStat: View {
    let value: String
    let label: String
    var isHighlight = false
    private let green     = Color(red: 0.18, green: 0.49, blue: 0.20)
    private let greenLight = Color(red: 0.91, green: 0.96, blue: 0.91)

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(isHighlight ? green : .primary)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(isHighlight ? greenLight : Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Widget config
struct GiveTrackHomeWidget: Widget {
    let kind = "GiveTrackHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GiveTrackProvider()) { entry in
            GiveTrackWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("GiveTrack Impact")
        .description("See your donation impact at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
