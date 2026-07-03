import XCTest
import SwiftData
@testable import CarSales

final class ValidationTests: XCTestCase {
    var container: ModelContainer!
    var context: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema([Car.self, Customer.self, Sale.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [config])
        context = ModelContext(container)
    }

    func testCarSaveSuccess() throws {
        let vm = CarFormViewModel(context: context)
        vm.brand = "Toyota"
        vm.model = "Corolla"
        vm.year = "2023"
        vm.price = "20000"
        vm.fuelType = .hybrid
        try vm.save()

        let repo = CarRepository(context: context)
        let cars = try repo.read()
        XCTAssertEqual(cars.count, 1)
        XCTAssertEqual(cars.first?.brand, "Toyota")
    }

    func testCarSaveFailsWithEmptyBrand() {
        let vm = CarFormViewModel(context: context)
        vm.brand = ""
        vm.model = "Corolla"
        vm.year = "2023"
        vm.price = "20000"
        XCTAssertThrowsError(try vm.save())
    }

    func testCarSaveFailsWithInvalidYear() {
        let vm = CarFormViewModel(context: context)
        vm.brand = "Ford"
        vm.model = "Focus"
        vm.year = "1700"
        vm.price = "1000"
        XCTAssertThrowsError(try vm.save())
    }

    func testCarSaveFailsWithZeroPrice() {
        let vm = CarFormViewModel(context: context)
        vm.brand = "Ford"
        vm.model = "Focus"
        vm.year = "2024"
        vm.price = "0"
        XCTAssertThrowsError(try vm.save())
    }

    func testCustomerSaveSuccess() throws {
        let vm = CustomerFormViewModel(context: context)
        vm.name = "Alice"
        vm.email = "alice@example.com"
        vm.isPremium = true
        try vm.save()

        let repo = CustomerRepository(context: context)
        let list = try repo.read()
        XCTAssertEqual(list.count, 1)
        XCTAssertTrue(list.first?.isPremium ?? false)
    }

    func testCustomerSaveFailsWithEmptyName() {
        let vm = CustomerFormViewModel(context: context)
        vm.name = ""
        XCTAssertThrowsError(try vm.save())
    }

    func testCustomerSaveFailsWithInvalidEmail() {
        let vm = CustomerFormViewModel(context: context)
        vm.name = "Bob"
        vm.email = "not-an-email"
        XCTAssertThrowsError(try vm.save())
    }

    func testSaleSaveSuccess() throws {
        let car = Car(brand: "Honda", model: "Civic", year: 2022, price: 18000)
        let customer = Customer(name: "Charlie")
        context.insert(car); context.insert(customer); try context.save()

        let vm = SaleFormViewModel(context: context)
        vm.selectedCar = car
        vm.selectedCustomer = customer
        vm.finalPrice = "17500"
        vm.paid = true
        try vm.save()

        let repo = SaleRepository(context: context)
        let list = try repo.read()
        XCTAssertEqual(list.count, 1)
        XCTAssertEqual(list.first?.finalPrice, 17500)
    }

    func testSaleSaveFailsWithoutCar() {
        let vm = SaleFormViewModel(context: context)
        vm.selectedCar = nil
        vm.selectedCustomer = Customer(name: "X")
        vm.finalPrice = "1000"
        XCTAssertThrowsError(try vm.save())
    }

    func testSaleSaveFailsWithoutCustomer() {
        let vm = SaleFormViewModel(context: context)
        vm.selectedCar = Car(brand: "A", model: "B", year: 2024, price: 1)
        vm.selectedCustomer = nil
        vm.finalPrice = "1000"
        XCTAssertThrowsError(try vm.save())
    }

    func testCarSearchFiltersByBrand() throws {
        let repo = CarRepository(context: context)
        try repo.create(Car(brand: "Toyota", model: "Yaris", year: 2020, price: 10000))
        try repo.create(Car(brand: "Ford", model: "Fiesta", year: 2019, price: 8000))
        let result = try repo.read(search: "toyo")
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.brand, "Toyota")
    }

    func testDeleteRemovesCar() throws {
        let repo = CarRepository(context: context)
        let car = Car(brand: "BMW", model: "M3", year: 2022, price: 60000)
        try repo.create(car)
        try repo.delete(car)
        XCTAssertEqual(try repo.read().count, 0)
    }
}
