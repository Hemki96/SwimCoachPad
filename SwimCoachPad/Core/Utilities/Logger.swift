//
//  Logger.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import Foundation
import os.log

struct Logger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "SwimCoachPad"
    
    static let app = os.Logger(subsystem: subsystem, category: "App")
    static let network = os.Logger(subsystem: subsystem, category: "Network")
    static let ui = os.Logger(subsystem: subsystem, category: "UI")
    static let data = os.Logger(subsystem: subsystem, category: "Data")
    
    private init() {}
}
