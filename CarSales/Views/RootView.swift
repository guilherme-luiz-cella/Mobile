import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context

    // ponytail: launch-arg "-startTab N" only to grab per-tab screenshots; harmless in prod (defaults to 0)
    @State private var tab = Int(ProcessInfo.processInfo.environment["startTab"] ?? "0") ?? 0

    var body: some View {
        TabView(selection: $tab) {
            CarsTab()
                .tabItem { Label("Cars", systemImage: "car.fill") }
                .tag(0)
            CustomersTab()
                .tabItem { Label("Customers", systemImage: "person.2.fill") }
                .tag(1)
            SalesTab()
                .tabItem { Label("Sales", systemImage: "dollarsign.circle.fill") }
                .tag(2)
        }
        .task {
            await Seeder.fetchMissingImages(context)
        }
    }
}

struct CarsTab: View {
    @Environment(\.modelContext) private var context
    @State private var selected: Car?

    var body: some View {
        NavigationSplitView {
            CarListView(selected: $selected)
                .navigationTitle("Cars")
        } detail: {
            if let car = selected {
                CarDetailView(car: car)
            } else {
                ContentUnavailableView("Select a car", systemImage: "car", description: Text("Pick a car from the list"))
            }
        }
    }
}

struct CustomersTab: View {
    var body: some View {
        NavigationStack {
            CustomerListView()
                .navigationTitle("Customers")
        }
    }
}

struct SalesTab: View {
    var body: some View {
        NavigationStack {
            SaleListView()
                .navigationTitle("Sales")
        }
    }
}
