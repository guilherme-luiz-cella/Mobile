import SwiftUI
import SwiftData

struct SaleListView: View {
    @Environment(\.modelContext) private var context
    @State private var vm: SaleListViewModel?
    @State private var showForm = false
    @State private var editing: Sale?
    @State private var pendingDelete: Sale?
    @State private var toast: ToastMessage?

    var body: some View {
        Group {
            if let vm {
                List {
                    ForEach(vm.sales) { s in
                        Button { editing = s } label: { SaleRow(sale: s) }
                            .buttonStyle(.plain)
                            .swipeActions {
                                Button(role: .destructive) { pendingDelete = s } label: { Label("Delete", systemImage: "trash") }
                            }
                    }
                }
                .searchable(text: Binding(get: { vm.search }, set: { vm.search = $0; vm.refresh() }))
                .overlay {
                    if vm.sales.isEmpty {
                        ContentUnavailableView("No sales", systemImage: "dollarsign.circle", description: Text("Tap + to add"))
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
            SaleFormView(sale: nil) { didSave in
                if didSave { toast = ToastMessage(text: "Sale saved", isError: false); vm?.refresh() }
            }
        }
        .sheet(item: $editing) { s in
            SaleFormView(sale: s) { didSave in
                if didSave { toast = ToastMessage(text: "Sale updated", isError: false); vm?.refresh() }
            }
        }
        .alert("Delete sale?", isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } })) {
            Button("Cancel", role: .cancel) { pendingDelete = nil }
            Button("Delete", role: .destructive) {
                if let s = pendingDelete {
                    do {
                        try vm?.delete(s)
                        toast = ToastMessage(text: "Sale deleted", isError: false)
                    } catch {
                        toast = ToastMessage(text: error.localizedDescription, isError: true)
                    }
                }
                pendingDelete = nil
            }
        } message: {
            Text("This sale will be removed.")
        }
        .toast($toast)
        .onAppear {
            if vm == nil { vm = SaleListViewModel(context: context) }
        }
    }
}

struct SaleRow: View {
    let sale: Sale

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(sale.customer?.name ?? "Unknown customer").font(.headline)
                Text("\(sale.car?.brand ?? "?") \(sale.car?.model ?? "?")")
                    .font(.subheadline).foregroundStyle(.secondary)
                Text(sale.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(priceString(sale.finalPrice)).bold()
                Text(sale.paid ? "Paid" : "Pending")
                    .font(.caption2)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background((sale.paid ? Color.green : Color.orange).opacity(0.2), in: Capsule())
            }
        }
        .padding(.vertical, 4)
    }
}

struct SaleFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let sale: Sale?
    let onComplete: (Bool) -> Void

    @State private var vm: SaleFormViewModel?
    @State private var toast: ToastMessage?

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(vm?.isEditing == true ? "Edit sale" : "New sale")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { onComplete(false); dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") { save() }
                    }
                }
                .toast($toast)
                .onAppear {
                    if vm == nil { vm = SaleFormViewModel(context: context, sale: sale) }
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let vm {
            Form {
                SaleCarSection(vm: vm)
                SaleCustomerSection(vm: vm)
                SalePaymentSection(vm: vm)
            }
        } else {
            ProgressView()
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
}

private struct SaleCarSection: View {
    @Bindable var vm: SaleFormViewModel

    private var selection: Binding<UUID?> {
        Binding(
            get: { vm.selectedCar?.id },
            set: { id in vm.selectedCar = vm.availableCars.first { $0.id == id } }
        )
    }

    var body: some View {
        Section("Car") {
            Picker("Car", selection: selection) {
                Text("Select").tag(UUID?.none)
                ForEach(vm.availableCars) { c in
                    let label = "\(c.brand) \(c.model) (\(c.year))"
                    Text(label).tag(UUID?.some(c.id))
                }
            }
        }
    }
}

private struct SaleCustomerSection: View {
    @Bindable var vm: SaleFormViewModel

    private var selection: Binding<UUID?> {
        Binding(
            get: { vm.selectedCustomer?.id },
            set: { id in vm.selectedCustomer = vm.availableCustomers.first { $0.id == id } }
        )
    }

    var body: some View {
        Section("Customer") {
            Picker("Customer", selection: selection) {
                Text("Select").tag(UUID?.none)
                ForEach(vm.availableCustomers) { c in
                    Text(c.name).tag(UUID?.some(c.id))
                }
            }
        }
    }
}

private struct SalePaymentSection: View {
    @Bindable var vm: SaleFormViewModel

    var body: some View {
        Section("Payment") {
            DatePicker("Date", selection: $vm.date, displayedComponents: .date)
            TextField("Final price", text: $vm.finalPrice)
                .keyboardType(.decimalPad)
            Toggle("Paid", isOn: $vm.paid)
        }
    }
}
