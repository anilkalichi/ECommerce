import Foundation

protocol FoodServiceProtocol {
    func fetchRestaurants() async throws -> [Restaurant]
    func fetchMenu(for restaurantID: String) async throws -> [FoodItem]
}

final class FoodService: FoodServiceProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }

    func fetchRestaurants() async throws -> [Restaurant] {
        do {
            return try await apiClient.get("/restaurants", responseType: [Restaurant].self)
        } catch {
            return [
                Restaurant(id: "r1", name: "Spice Villa", cuisine: "Indian", rating: 4.6),
                Restaurant(id: "r2", name: "Napoli Corner", cuisine: "Italian", rating: 4.5),
                Restaurant(id: "r3", name: "Sushi Harbor", cuisine: "Japanese", rating: 4.7)
            ]
        }
    }

    func fetchMenu(for restaurantID: String) async throws -> [FoodItem] {
        do {
            return try await apiClient.get("/restaurants/\(restaurantID)/menu", responseType: [FoodItem].self)
        } catch {
            return [
                FoodItem(id: "i1", restaurantID: restaurantID, name: "Paneer Tikka", description: "Smoky cottage cheese skewers", price: 9.99),
                FoodItem(id: "i2", restaurantID: restaurantID, name: "Veg Biryani", description: "Aromatic basmati and vegetables", price: 11.49),
                FoodItem(id: "i3", restaurantID: restaurantID, name: "Masala Dosa", description: "Crispy crepe with spiced potato filling", price: 8.75)
            ]
        }
    }
}
