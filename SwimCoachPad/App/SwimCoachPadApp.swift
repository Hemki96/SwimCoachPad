//
//  SwimCoachPadApp.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import SwiftUI

@main
struct SwimCoachPadApp: App {
    let coreDataStack = CoreDataStack.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, coreDataStack.context)
                .environmentObject(coreDataStack)
                .onAppear {
                    setupApp()
                }
        }
    }
    
    private func setupApp() {
        Logger.app.info("SwimCoachPad app started")
        
        #if DEBUG
        coreDataStack.printDatabaseLocation()
        
        // Create seed data if needed in debug builds
        Task {
            do {
                let seedManager = SeedDataManager.shared
                let hasSeedData = try await seedManager.hasSeedData()
                
                if !hasSeedData {
                    Logger.app.info("Creating seed data for development...")
                    try await seedManager.createSeedData()
                    Logger.app.info("Seed data created successfully")
                }
            } catch {
                Logger.app.error("Failed to create seed data: \(error.localizedDescription)")
            }
        }
        #endif
    }
}
