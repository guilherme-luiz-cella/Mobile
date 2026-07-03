import SwiftUI
import SwiftData
import PhotosUI

struct CarListView: View {
    @Environment(\.modelContext) private var context
    @State private var vm: CarListViewModel?
    @State private var showForm = false
    @State private var editing: Car?
    @State private var pendingDelete: Car?
    @State private var toast: ToastMessage?
    @Binding var selected: Car?

    let columns = [GridItem(.adaptive(minimum: 160), spacing: 12)]

    var body: some View {
        Group {
            if let vm {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(vm.cars) { car in
                            CarCard(car: car)
                                .onTapGesture { editing = car }
                                .contextMenu {
                                    Button("Edit") { editing = car }
                                    Button("Delete", role: .destructive) { pendingDelete = car }
                                }
                        }
                    }
                    .padding()
                }
                .searchable(text: Binding(get: { vm.search }, set: { vm.search = $0; vm.refresh() }))
                .overlay {
                    if vm.cars.isEmpty {
                        ContentUnavailableView("No cars", systemImage: "car", description: Text("Tap + to add"))
                    }
                }
            } else {
                ProgressView()
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showForm = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showForm) {
            CarFormView(car: nil) { didSave in
                if didSave {
                    toast = ToastMessage(text: "Car saved", isError: false)
                    vm?.refresh()
                }
            }
        }
        .sheet(item: $editing) { car in
            CarFormView(
                car: car,
                onComplete: { didSave in
                    if didSave {
                        toast = ToastMessage(text: "Car updated", isError: false)
                        vm?.refresh()
                    }
                },
                onDelete: {
                    toast = ToastMessage(text: "Car deleted", isError: false)
                    vm?.refresh()
                }
            )
        }
        .alert("Delete car?", isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } })) {
            Button("Cancel", role: .cancel) { pendingDelete = nil }
            Button("Delete", role: .destructive) {
                if let car = pendingDelete {
                    do {
                        try vm?.delete(car)
                        if selected == car { selected = nil }
                        toast = ToastMessage(text: "Car deleted", isError: false)
                    } catch {
                        toast = ToastMessage(text: error.localizedDescription, isError: true)
                    }
                }
                pendingDelete = nil
            }
        } message: {
            if let c = pendingDelete {
                Text("\(c.brand) \(c.model) will be removed.")
            }
        }
        .toast($toast)
        .onAppear {
            if vm == nil { vm = CarListViewModel(context: context) }
        }
    }
}

struct CarCard: View {
    let car: Car

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack {
                if let data = car.imageData, let img = UIImage(data: data) {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "car")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(height: 110)
            .frame(maxWidth: .infinity)
            .background(Color.gray.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text("\(car.brand) \(car.model)")
                .font(.headline)
                .lineLimit(1)
            Text("\(car.year) - \(car.color.isEmpty ? "-" : car.color)")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(priceString(car.price))
                .font(.subheadline)
                .bold()
            HStack(spacing: 6) {
                if car.isAvailable {
                    Text("Available").font(.caption2).padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color.green.opacity(0.2), in: Capsule())
                } else {
                    Text("Sold").font(.caption2).padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color.red.opacity(0.2), in: Capsule())
                }
                Text(car.fuelType.rawValue).font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}

struct CarDetailView: View {
    let car: Car
    @State private var editing: Car?
    @State private var toast: ToastMessage?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if let data = car.imageData, let img = UIImage(data: data) {
                    Image(uiImage: img).resizable().scaledToFit()
                        .frame(maxHeight: 260)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                Text("\(car.brand) \(car.model)").font(.largeTitle).bold()
                Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 6) {
                    GridRow { Text("Year").bold(); Text("\(car.year)") }
                    GridRow { Text("Color").bold(); Text(car.color.isEmpty ? "-" : car.color) }
                    GridRow { Text("Mileage").bold(); Text("\(car.mileage) km") }
                    GridRow { Text("Fuel").bold(); Text(car.fuelType.rawValue) }
                    GridRow { Text("AC").bold(); Text(car.hasAirConditioning ? "Yes" : "No") }
                    GridRow { Text("Status").bold(); Text(car.isAvailable ? "Available" : "Sold") }
                    GridRow { Text("Price").bold(); Text(priceString(car.price)).bold() }
                }
                .padding(.top)
            }
            .padding()
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { editing = car }
            }
        }
        .sheet(item: $editing) { c in
            CarFormView(car: c) { didSave in
                if didSave { toast = ToastMessage(text: "Car updated", isError: false) }
            }
        }
        .toast($toast)
        .navigationTitle("Details")
    }
}

struct CarFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let car: Car?
    let onComplete: (Bool) -> Void
    var onDelete: (() -> Void)? = nil

    @State private var vm: CarFormViewModel?
    @State private var toast: ToastMessage?
    @State private var photoItem: PhotosPickerItem?
    @State private var showDeleteAlert = false

    var body: some View {
        NavigationStack {
            Group {
                if let vm {
                    Form {
                        Section("Identification") {
                            TextField("Brand", text: Binding(get: { vm.brand }, set: { vm.brand = $0 }))
                            TextField("Model", text: Binding(get: { vm.model }, set: { vm.model = $0 }))
                            TextField("Color", text: Binding(get: { vm.color }, set: { vm.color = $0 }))
                        }
                        Section("Specs") {
                            TextField("Year", text: Binding(get: { vm.year }, set: { vm.year = $0 }))
                                .keyboardType(.numberPad)
                            TextField("Price", text: Binding(get: { vm.price }, set: { vm.price = $0 }))
                                .keyboardType(.decimalPad)
                            TextField("Mileage (km)", text: Binding(get: { vm.mileage }, set: { vm.mileage = $0 }))
                                .keyboardType(.numberPad)
                            Picker("Fuel", selection: Binding(get: { vm.fuelType }, set: { vm.fuelType = $0 })) {
                                ForEach(FuelType.allCases) { Text($0.rawValue).tag($0) }
                            }
                            .pickerStyle(.segmented)
                        }
                        Section("Options") {
                            Toggle("Available", isOn: Binding(get: { vm.isAvailable }, set: { vm.isAvailable = $0 }))
                            Toggle("Air conditioning", isOn: Binding(get: { vm.hasAirConditioning }, set: { vm.hasAirConditioning = $0 }))
                        }
                        Section("Photo") {
                            if let data = vm.imageData, let img = UIImage(data: data) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxHeight: 180)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            PhotosPicker(selection: $photoItem, matching: .images) {
                                Label(vm.imageData == nil ? "Pick photo" : "Change photo", systemImage: "photo")
                            }
                            if vm.imageData != nil {
                                Button("Remove photo", role: .destructive) { vm.imageData = nil }
                            }
                        }
                        if vm.isEditing {
                            Section {
                                Button(role: .destructive) {
                                    showDeleteAlert = true
                                } label: {
                                    Label("Delete car", systemImage: "trash")
                                        .frame(maxWidth: .infinity)
                                }
                            }
                        }
                    }
                } else {
                    ProgressView()
                }
            }
            .navigationTitle(vm?.isEditing == true ? "Edit car" : "New car")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onComplete(false); dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
            .toast($toast)
            .alert("Delete car?", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) { performDelete() }
            } message: {
                if let c = car { Text("\(c.brand) \(c.model) will be removed.") }
            }
            .onAppear {
                if vm == nil { vm = CarFormViewModel(context: context, car: car) }
            }
            .onChange(of: photoItem) {
                Task {
                    if let item = photoItem,
                       let data = try? await item.loadTransferable(type: Data.self) {
                        vm?.imageData = data
                    }
                }
            }
        }
    }

    private func save() {
        guard let vm else { return }
        do {
            try vm.save()
            onComplete(true)
            dismiss()
        } catch {
            toast = ToastMessage(text: error.localizedDescription, isError: true)
        }
    }

    private func performDelete() {
        guard let vm else { return }
        do {
            try vm.delete()
            onDelete?()
            dismiss()
        } catch {
            toast = ToastMessage(text: error.localizedDescription, isError: true)
        }
    }
}
