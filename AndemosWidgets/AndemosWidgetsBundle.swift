//
//  AndemosWidgetsBundle.swift
//  AndemosWidgets
//
//  Created by Jacob Ignatius Lain on 11/12/26.
//
//  Today in the Church's year, today's practices, and the Rosary in progress.
//

import SwiftUI
import WidgetKit

@main
struct AndemosWidgetsBundle: WidgetBundle {
    var body: some Widget {
        TodayWidget()
        PracticesWidget()
        RosaryLiveActivityWidget()
    }
}
