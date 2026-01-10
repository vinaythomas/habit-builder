import CoreData

/// Manages the Core Data stack for the app
struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    // MARK: - Initialization

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "HabitTracker")

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Failed to load Core Data stack: \(error.localizedDescription)")
            }
        }

        // Configure merge policy for conflict resolution
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    // MARK: - Preview Support

    /// Preview instance with sample data for SwiftUI previews
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let viewContext = controller.container.viewContext

        // Create sample habits for preview
        for i in 0..<3 {
            let habit = Habit(context: viewContext)
            habit.id = UUID()
            habit.name = ["Walk 10k steps", "Drink 8 glasses of water", "Read for 30 minutes"][i]
            habit.createdAt = Date().addingTimeInterval(TimeInterval(-i * 3600))
        }

        do {
            try viewContext.save()
        } catch {
            print("Failed to save preview context: \(error)")
        }

        return controller
    }()

    // MARK: - Convenience Methods

    /// Saves the view context if there are changes
    func saveContext() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                print("Error saving context: \(nsError), \(nsError.userInfo)")
            }
        }
    }
}
