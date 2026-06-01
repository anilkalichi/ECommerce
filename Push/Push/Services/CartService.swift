import Foundation

final class CartService {
    static let shared = CartService()

    private(set) var items: [CartItem] = []

    private init() {}

    func add(_ foodItem: FoodItem) {
        if let index = items.firstIndex(where: { $0.item.id == foodItem.id }) {
            items[index].quantity += 1
        } else {
            items.append(CartItem(item: foodItem, quantity: 1))
        }
    }

    func remove(foodItemID: String) {
        items.removeAll { $0.item.id == foodItemID }
    }

    func clear() {
        items.removeAll()
    }

    var totalAmount: Double {
        items.reduce(0) { $0 + ($1.item.price * Double($1.quantity)) }
    }

    var itemIDs: [String] {
        items.map { $0.item.id }
    }
}
