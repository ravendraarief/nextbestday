//
//  WeatherWidgetBundle.swift
//  WeatherWidget
//
//  Created by arief on 11/2/2026.
//

import WidgetKit
import SwiftUI

struct WeatherWidgetBundle: WidgetBundle {
    var body: some Widget {
        WeatherWidget()
        WeatherWidgetControl()
        WeatherWidgetLiveActivity()
    }
}
