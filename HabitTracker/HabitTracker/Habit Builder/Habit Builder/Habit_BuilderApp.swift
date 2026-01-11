import SwiftUI
import CoreData

 @main
 struct HabitTrackerApp: App {
     let persistenceController = PersistenceController.shared
     @StateObject private var notificationManager = NotificationManager.shared

     var body: some Scene {
         WindowGroup {
             HabitListView(context: persistenceController.container.viewContext)
                 .environment(\.managedObjectContext, persistenceController.container.viewContext)
                 .environmentObject(notificationManager)
                 .onAppear {
                     // Clear badge when app opens
                     notificationManager.clearBadge()
                 }
                 .task {
                     // Perform one-time migration from old notification system
                     if !UserDefaults.standard.bool(forKey: "notificationSystemMigrated") {
                         await notificationManager.migrateFromOldNotificationSystem()
                     }
                 }
         }
     }
 }

