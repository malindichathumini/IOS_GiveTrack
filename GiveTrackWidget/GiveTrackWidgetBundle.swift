import WidgetKit
import SwiftUI

@main
struct GiveTrackWidgetBundle: WidgetBundle {
    var body: some Widget {
        GiveTrackHomeWidget()
        GiveTrackLiveActivityWidget()
    }
}
