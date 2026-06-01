import Foundation

@MainActor
final class RestaurantListViewModel {
    private let foodService: FoodServiceProtocol
    private(set) var restaurants: [Restaurant] = []

    init(foodService: FoodServiceProtocol = FoodService()) {
        self.foodService = foodService
    }

    func loadRestaurants() async {
        do {
            restaurants = try await foodService.fetchRestaurants()
        } catch {
            restaurants = []
        }
    }
}
