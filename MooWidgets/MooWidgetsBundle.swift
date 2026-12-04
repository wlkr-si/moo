import SwiftUI
import WidgetKit

@main
struct MooWidgetsBundle: WidgetBundle {
    var body: some Widget {
        LockWidget()
        HomeWidget()
        LogLeftControl()
        LogRightControl()
        DinnerBellActivity()
    }
}
