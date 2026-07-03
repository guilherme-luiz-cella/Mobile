import Foundation
import SwiftData

enum FuelType: String, CaseIterable, Codable, Identifiable {
    case gasoline = "Gasoline"
    case diesel   = "Diesel"
    case electric = "Electric"
    case hybrid   = "Hybrid"
    var id: String { rawValue }
}

@Model
final class Car {
    @Attribute(.unique) var id: UUID
    var brand: String
    var model: String
    var year: Int
    var price: Double
    var mileage: Int
    var color: String
    var isAvailable: Bool
    var hasAirConditioning: Bool
    var fuelTypeRaw: String
    var imageData: Data?
    var createdAt: Date

    var fuelType: FuelType {
        get { FuelType(rawValue: fuelTypeRaw) ?? .gasoline }
        set { fuelTypeRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        brand: String,
        model: String,
        year: Int,
        price: Double,
        mileage: Int = 0,
        color: String = "",
        isAvailable: Bool = true,
        hasAirConditioning: Bool = false,
        fuelType: FuelType = .gasoline,
        imageData: Data? = nil
    ) {
        self.id = id
        self.brand = brand
        self.model = model
        self.year = year
        self.price = price
        self.mileage = mileage
        self.color = color
        self.isAvailable = isAvailable
        self.hasAirConditioning = hasAirConditioning
        self.fuelTypeRaw = fuelType.rawValue
        self.imageData = imageData
        self.createdAt = Date()
    }
}

@Model
final class Customer {
    @Attribute(.unique) var id: UUID
    var name: String
    var email: String
    var phone: String
    var isPremium: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        email: String = "",
        phone: String = "",
        isPremium: Bool = false
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.phone = phone
        self.isPremium = isPremium
        self.createdAt = Date()
    }
}

@Model
final class Sale {
    @Attribute(.unique) var id: UUID
    var car: Car?
    var customer: Customer?
    var date: Date
    var finalPrice: Double
    var paid: Bool

    init(
        id: UUID = UUID(),
        car: Car?,
        customer: Customer?,
        date: Date = Date(),
        finalPrice: Double,
        paid: Bool = false
    ) {
        self.id = id
        self.car = car
        self.customer = customer
        self.date = date
        self.finalPrice = finalPrice
        self.paid = paid
    }
}
