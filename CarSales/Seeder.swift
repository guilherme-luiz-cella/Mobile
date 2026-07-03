import Foundation
import SwiftData

enum Seeder {
    static func seedIfEmpty(_ context: ModelContext) {
        let carRepo = CarRepository(context: context)
        let customerRepo = CustomerRepository(context: context)
        let saleRepo = SaleRepository(context: context)

        let existing = (try? carRepo.read().count) ?? 0
        guard existing == 0 else { return }

        let cars = [
            Car(brand: "Toyota",  model: "Corolla",  year: 2022, price: 22000, mileage: 18000, color: "White",  isAvailable: true,  hasAirConditioning: true,  fuelType: .gasoline),
            Car(brand: "Tesla",   model: "Model 3",  year: 2023, price: 41000, mileage: 9000,  color: "Black",  isAvailable: true,  hasAirConditioning: true,  fuelType: .electric),
            Car(brand: "Honda",   model: "Civic",    year: 2021, price: 19500, mileage: 32000, color: "Silver", isAvailable: false, hasAirConditioning: true,  fuelType: .gasoline),
            Car(brand: "Ford",    model: "Ranger",   year: 2020, price: 28000, mileage: 55000, color: "Blue",   isAvailable: true,  hasAirConditioning: true,  fuelType: .diesel),
            Car(brand: "Toyota",  model: "Prius",    year: 2024, price: 31000, mileage: 4000,  color: "Gray",   isAvailable: true,  hasAirConditioning: true,  fuelType: .hybrid),
            Car(brand: "BMW",     model: "M3",       year: 2019, price: 48000, mileage: 41000, color: "Red",    isAvailable: false, hasAirConditioning: true,  fuelType: .gasoline),
            Car(brand: "Hyundai", model: "Tucson",   year: 2022, price: 26500, mileage: 21000, color: "Green",  isAvailable: true,  hasAirConditioning: true,  fuelType: .gasoline),
            Car(brand: "Nissan",  model: "Leaf",     year: 2021, price: 17000, mileage: 28000, color: "White",  isAvailable: true,  hasAirConditioning: true,  fuelType: .electric),
        ]
        cars.forEach { try? carRepo.create($0) }

        let customers = [
            Customer(name: "Alice Johnson", email: "alice@example.com", phone: "+1 555 0101", isPremium: true),
            Customer(name: "Bob Smith",     email: "bob@example.com",   phone: "+1 555 0102", isPremium: false),
            Customer(name: "Carla Diaz",    email: "carla@example.com", phone: "+1 555 0103", isPremium: true),
            Customer(name: "Daniel Lee",    email: "daniel@example.com",phone: "+1 555 0104", isPremium: false),
            Customer(name: "Erin Wallace",  email: "erin@example.com",  phone: "+1 555 0105", isPremium: false),
        ]
        customers.forEach { try? customerRepo.create($0) }

        let cal = Calendar.current
        let now = Date()
        let sales: [Sale] = [
            Sale(car: cars[2], customer: customers[0], date: cal.date(byAdding: .day, value: -3,  to: now)!, finalPrice: 19000, paid: true),
            Sale(car: cars[5], customer: customers[2], date: cal.date(byAdding: .day, value: -10, to: now)!, finalPrice: 47000, paid: true),
            Sale(car: cars[0], customer: customers[1], date: cal.date(byAdding: .day, value: -1,  to: now)!, finalPrice: 21500, paid: false),
        ]
        sales.forEach { try? saleRepo.create($0) }
    }

    @MainActor
    static func fetchMissingImages(_ context: ModelContext) async {
        let repo = CarRepository(context: context)
        let cars = (try? repo.read()) ?? []
        var changed = false
        for car in cars where car.imageData == nil {
            guard let url = imaginURL(for: car) else { continue }
            if let (data, _) = try? await URLSession.shared.data(from: url) {
                car.imageData = data
                changed = true
            }
        }
        if changed { try? repo.update() }
    }

    private static func imaginURL(for car: Car) -> URL? {
        var c = URLComponents(string: "https://cdn.imagin.studio/getImage")
        c?.queryItems = [
            URLQueryItem(name: "customer",    value: "img"),
            URLQueryItem(name: "make",        value: car.brand.lowercased()),
            URLQueryItem(name: "modelFamily", value: car.model.lowercased()),
            URLQueryItem(name: "modelYear",   value: "\(car.year)"),
            URLQueryItem(name: "angle",       value: "23"),
        ]
        return c?.url
    }
}
