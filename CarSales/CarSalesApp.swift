import SwiftUI
import SwiftData

@main
struct CarSalesApp: App {
    var sharedContainer: ModelContainer = {
        let schema = Schema([Car.self, Customer.self, Sale.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            let container = try ModelContainer(for: schema, configurations: [config])
            Seeder.seedIfEmpty(ModelContext(container))
            return container
        } catch {
            fatalError("ModelContainer failed: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(sharedContainer)
    }
}
