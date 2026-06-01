import Foundation

@MainActor
final class MenuViewModel {
    private let foodService: FoodServiceProtocol
    private let restaurant: Restaurant
    private(set) var menu: [FoodItem] = []

    init(restaurant: Restaurant, foodService: FoodServiceProtocol = FoodService()) {
        self.restaurant = restaurant
        self.foodService = foodService
    }

    var title: String {
        restaurant.name
    }

    func loadMenu() async {
        do {
            menu = try await foodService.fetchMenu(for: restaurant.id)
        } catch {
            menu = []
        }
    }

    func addToCart(item: FoodItem) {
        CartService.shared.add(item)
    }
}
