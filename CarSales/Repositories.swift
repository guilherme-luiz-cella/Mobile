import Foundation
import SwiftData

struct CarRepository {
    let context: ModelContext

    func create(_ car: Car) throws {
        context.insert(car)
        try context.save()
    }

    func read(search: String = "") throws -> [Car] {
        let term = search.trimmingCharacters(in: .whitespaces)
        var descriptor = FetchDescriptor<Car>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        if !term.isEmpty {
            descriptor.predicate = #Predicate<Car> {
                $0.brand.localizedStandardContains(term) ||
                $0.model.localizedStandardContains(term) ||
                $0.color.localizedStandardContains(term)
            }
        }
        return try context.fetch(descriptor)
    }

    func update() throws {
        try context.save()
    }

    func delete(_ car: Car) throws {
        context.delete(car)
        try context.save()
    }
}

struct CustomerRepository {
    let context: ModelContext

    func create(_ c: Customer) throws {
        context.insert(c)
        try context.save()
    }

    func read(search: String = "") throws -> [Customer] {
        let term = search.trimmingCharacters(in: .whitespaces)
        var descriptor = FetchDescriptor<Customer>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        if !term.isEmpty {
            descriptor.predicate = #Predicate<Customer> {
                $0.name.localizedStandardContains(term) ||
                $0.email.localizedStandardContains(term) ||
                $0.phone.localizedStandardContains(term)
            }
        }
        return try context.fetch(descriptor)
    }

    func update() throws {
        try context.save()
    }

    func delete(_ c: Customer) throws {
        context.delete(c)
        try context.save()
    }
}

struct SaleRepository {
    let context: ModelContext

    func create(_ s: Sale) throws {
        context.insert(s)
        try context.save()
    }

    func read(search: String = "") throws -> [Sale] {
        let descriptor = FetchDescriptor<Sale>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        let all = try context.fetch(descriptor)
        let term = search.trimmingCharacters(in: .whitespaces).lowercased()
        if term.isEmpty { return all }
        return all.filter {
            ($0.customer?.name.lowercased().contains(term) ?? false) ||
            ($0.car?.brand.lowercased().contains(term) ?? false) ||
            ($0.car?.model.lowercased().contains(term) ?? false)
        }
    }

    func update() throws {
        try context.save()
    }

    func delete(_ s: Sale) throws {
        context.delete(s)
        try context.save()
    }
}
