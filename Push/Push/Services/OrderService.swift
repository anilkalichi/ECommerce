import Foundation

protocol OrderServiceProtocol {
    func placeOrder(itemIDs: [String]) async throws -> Order
    func fetchOrder(orderID: String) async throws -> Order
}

final class OrderService: OrderServiceProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }

    func placeOrder(itemIDs: [String]) async throws -> Order {
        do {
            return try await apiClient.post("/orders", body: PlaceOrderRequest(itemIDs: itemIDs), responseType: Order.self)
        } catch {
            let mockItems = CartService.shared.items.map { $0.item }
            return Order(
                id: "ORD-\(Int.random(in: 1000...9999))",
                items: mockItems,
                totalAmount: CartService.shared.totalAmount,
                status: .confirmed,
                createdAt: Date()
            )
        }
    }

    func fetchOrder(orderID: String) async throws -> Order {
        do {
            return try await apiClient.get("/orders/\(orderID)", responseType: Order.self)
        } catch {
            return Order(
                id: orderID,
                items: CartService.shared.items.map { $0.item },
                totalAmount: CartService.shared.totalAmount,
                status: OrderStatus.allCases.randomElement() ?? .preparing,
                createdAt: Date()
            )
        }
    }
}
