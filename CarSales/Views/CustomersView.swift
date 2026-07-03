import SwiftUI
import SwiftData

struct CustomerListView: View {
    @Environment(\.modelContext) private var context
    @State private var vm: CustomerListViewModel?
    @State private var showForm = false
    @State private var editing: Customer?
    @State private var pendingDelete: Customer?
    @State private var toast: ToastMessage?

    var body: some View {
        Group {
            if let vm {
                List {
                    ForEach(vm.customers) { c in
                        Button { editing = c } label: { CustomerRow(customer: c) }
                            .buttonStyle(.plain)
                            .swipeActions {
                                Button(role: .destructive) { pendingDelete = c } label: { Label("Delete", systemImage: "trash") }
                            }
                    }
                }
                .searchable(text: Binding(get: { vm.search }, set: { vm.search = $0; vm.refresh() }))
                .overlay {
                    if vm.customers.isEmpty {
                        ContentUnavailableView("No customers", systemImage: "person.2", description: Text("Tap + to add"))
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
            CustomerFormView(customer: nil) { didSave in
                if didSave { toast = ToastMessage(text: "Customer saved", isError: false); vm?.refresh() }
            }
        }
        .sheet(item: $editing) { c in
            CustomerFormView(customer: c) { didSave in
                if didSave { toast = ToastMessage(text: "Customer updated", isError: false); vm?.refresh() }
            }
        }
        .alert("Delete customer?", isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } })) {
            Button("Cancel", role: .cancel) { pendingDelete = nil }
            Button("Delete", role: .destructive) {
                if let c = pendingDelete {
                    do {
                        try vm?.delete(c)
                        toast = ToastMessage(text: "Customer deleted", isError: false)
                    } catch {
                        toast = ToastMessage(text: error.localizedDescription, isError: true)
                    }
                }
                pendingDelete = nil
            }
        } message: {
            if let c = pendingDelete { Text("\(c.name) will be removed.") }
        }
        .toast($toast)
        .onAppear {
            if vm == nil { vm = CustomerListViewModel(context: context) }
        }
    }
}

struct CustomerRow: View {
    let customer: Customer

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: customer.isPremium ? "star.circle.fill" : "person.crop.circle")
                .font(.title)
                .foregroundStyle(customer.isPremium ? .yellow : .secondary)
            VStack(alignment: .leading) {
                Text(customer.name).font(.headline)
                if !customer.email.isEmpty {
                    Text(customer.email).font(.caption).foregroundStyle(.secondary)
                }
                if !customer.phone.isEmpty {
                    Text(customer.phone).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            if customer.isPremium {
                Text("PREMIUM").font(.caption2).bold().foregroundStyle(.orange)
            }
        }
        .padding(.vertical, 4)
    }
}

struct CustomerFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let customer: Customer?
    let onComplete: (Bool) -> Void

    @State private var vm: CustomerFormViewModel?
    @State private var toast: ToastMessage?

    var body: some View {
        NavigationStack {
            Group {
                if let vm {
                    Form {
                        Section("Personal") {
                            TextField("Name", text: Binding(get: { vm.name }, set: { vm.name = $0 }))
                            TextField("Email", text: Binding(get: { vm.email }, set: { vm.email = $0 }))
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                            TextField("Phone", text: Binding(get: { vm.phone }, set: { vm.phone = $0 }))
                                .keyboardType(.phonePad)
                        }
                        Section("Status") {
                            Toggle("Premium customer", isOn: Binding(get: { vm.isPremium }, set: { vm.isPremium = $0 }))
                        }
                    }
                } else {
                    ProgressView()
                }
            }
            .navigationTitle(vm?.isEditing == true ? "Edit customer" : "New customer")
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
                if vm == nil { vm = CustomerFormViewModel(context: context, customer: customer) }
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
}
