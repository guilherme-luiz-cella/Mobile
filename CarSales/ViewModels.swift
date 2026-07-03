import Foundation
import SwiftData
import Observation

enum ValidationError: LocalizedError {
    case empty(String)
    case invalidYear
    case invalidPrice
    case invalidEmail
    case noCar
    case noCustomer

    var errorDescription: String? {
        switch self {
        case .empty(let f):  return "\(f) is required"
        case .invalidYear:   return "Invalid year"
        case .invalidPrice:  return "Price must be greater than zero"
        case .invalidEmail:  return "Invalid email"
        case .noCar:         return "Select a car"
        case .noCustomer:    return "Select a customer"
        }
    }
}

@Observable
final class CarListViewModel {
    var search: String = ""
    var cars: [Car] = []
    private let repo: CarRepository

    init(context: ModelContext) {
        self.repo = CarRepository(context: context)
        refresh()
    }

    func refresh() {
        cars = (try? repo.read(search: search)) ?? []
    }

    func delete(_ car: Car) throws {
        try repo.delete(car)
        refresh()
    }
}

@Observable
final class CarFormViewModel {
    var brand: String = ""
    var model: String = ""
    var year: String = "\(Calendar.current.component(.year, from: Date()))"
    var price: String = ""
    var mileage: String = "0"
    var color: String = ""
    var isAvailable: Bool = true
    var hasAirConditioning: Bool = false
    var fuelType: FuelType = .gasoline
    var imageData: Data? = nil

    private let repo: CarRepository
    private let editing: Car?

    init(context: ModelContext, car: Car? = nil) {
        self.repo = CarRepository(context: context)
        self.editing = car
        if let c = car {
            brand = c.brand
            model = c.model
            year = "\(c.year)"
            price = String(format: "%.2f", c.price)
            mileage = "\(c.mileage)"
            color = c.color
            isAvailable = c.isAvailable
            hasAirConditioning = c.hasAirConditioning
            fuelType = c.fuelType
            imageData = c.imageData
        }
    }

    var isEditing: Bool { editing != nil }

    func delete() throws {
        guard let c = editing else { return }
        try repo.delete(c)
    }

    func validate() throws -> (year: Int, price: Double, mileage: Int) {
        if brand.trimmingCharacters(in: .whitespaces).isEmpty { throw ValidationError.empty("Brand") }
        if model.trimmingCharacters(in: .whitespaces).isEmpty { throw ValidationError.empty("Model") }
        guard let y = Int(year), y >= 1900, y <= Calendar.current.component(.year, from: Date()) + 1 else {
            throw ValidationError.invalidYear
        }
        let normalized = price.replacingOccurrences(of: ",", with: ".")
        guard let p = Double(normalized), p > 0 else { throw ValidationError.invalidPrice }
        let m = Int(mileage) ?? 0
        return (y, p, m)
    }

    func save() throws {
        let v = try validate()
        if let c = editing {
            c.brand = brand
            c.model = model
            c.year = v.year
            c.price = v.price
            c.mileage = v.mileage
            c.color = color
            c.isAvailable = isAvailable
            c.hasAirConditioning = hasAirConditioning
            c.fuelType = fuelType
            c.imageData = imageData
            try repo.update()
        } else {
            let car = Car(
                brand: brand, model: model, year: v.year, price: v.price,
                mileage: v.mileage, color: color, isAvailable: isAvailable,
                hasAirConditioning: hasAirConditioning, fuelType: fuelType,
                imageData: imageData
            )
            try repo.create(car)
        }
    }
}

@Observable
final class CustomerListViewModel {
    var search: String = ""
    var customers: [Customer] = []
    private let repo: CustomerRepository

    init(context: ModelContext) {
        self.repo = CustomerRepository(context: context)
        refresh()
    }

    func refresh() {
        customers = (try? repo.read(search: search)) ?? []
    }

    func delete(_ c: Customer) throws {
        try repo.delete(c)
        refresh()
    }
}

@Observable
final class CustomerFormViewModel {
    var name: String = ""
    var email: String = ""
    var phone: String = ""
    var isPremium: Bool = false

    private let repo: CustomerRepository
    private let editing: Customer?

    init(context: ModelContext, customer: Customer? = nil) {
        self.repo = CustomerRepository(context: context)
        self.editing = customer
        if let c = customer {
            name = c.name
            email = c.email
            phone = c.phone
            isPremium = c.isPremium
        }
    }

    var isEditing: Bool { editing != nil }

    func validate() throws {
        if name.trimmingCharacters(in: .whitespaces).isEmpty { throw ValidationError.empty("Name") }
        if !email.isEmpty {
            let ok = email.contains("@") && email.contains(".") && email.count >= 5
            if !ok { throw ValidationError.invalidEmail }
        }
    }

    func save() throws {
        try validate()
        if let c = editing {
            c.name = name
            c.email = email
            c.phone = phone
            c.isPremium = isPremium
            try repo.update()
        } else {
            try repo.create(Customer(name: name, email: email, phone: phone, isPremium: isPremium))
        }
    }
}

@Observable
final class SaleListViewModel {
    var search: String = ""
    var sales: [Sale] = []
    private let repo: SaleRepository

    init(context: ModelContext) {
        self.repo = SaleRepository(context: context)
        refresh()
    }

    func refresh() {
        sales = (try? repo.read(search: search)) ?? []
    }

    func delete(_ s: Sale) throws {
        try repo.delete(s)
        refresh()
    }
}

@Observable
final class SaleFormViewModel {
    var selectedCar: Car?
    var selectedCustomer: Customer?
    var date: Date = Date()
    var finalPrice: String = ""
    var paid: Bool = false

    var availableCars: [Car] = []
    var availableCustomers: [Customer] = []

    private let saleRepo: SaleRepository
    private let carRepo: CarRepository
    private let customerRepo: CustomerRepository
    private let editing: Sale?

    init(context: ModelContext, sale: Sale? = nil) {
        self.saleRepo = SaleRepository(context: context)
        self.carRepo = CarRepository(context: context)
        self.customerRepo = CustomerRepository(context: context)
        self.editing = sale
        availableCars = (try? carRepo.read()) ?? []
        availableCustomers = (try? customerRepo.read()) ?? []
        if let s = sale {
            selectedCar = s.car
            selectedCustomer = s.customer
            date = s.date
            finalPrice = String(format: "%.2f", s.finalPrice)
            paid = s.paid
        }
    }

    var isEditing: Bool { editing != nil }

    func validate() throws -> Double {
        guard selectedCar != nil else { throw ValidationError.noCar }
        guard selectedCustomer != nil else { throw ValidationError.noCustomer }
        let normalized = finalPrice.replacingOccurrences(of: ",", with: ".")
        guard let p = Double(normalized), p > 0 else { throw ValidationError.invalidPrice }
        return p
    }

    func save() throws {
        let p = try validate()
        if let s = editing {
            s.car = selectedCar
            s.customer = selectedCustomer
            s.date = date
            s.finalPrice = p
            s.paid = paid
            try saleRepo.update()
        } else {
            let sale = Sale(car: selectedCar, customer: selectedCustomer, date: date, finalPrice: p, paid: paid)
            try saleRepo.create(sale)
        }
    }
}
