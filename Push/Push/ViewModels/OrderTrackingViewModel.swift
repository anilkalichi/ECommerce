import Foundation

@MainActor
final class OrderTrackingViewModel {
    private let orderService: OrderServiceProtocol
    private(set) var order: Order?

    init(orderService: OrderServiceProtocol = OrderService()) {
        self.orderService = orderService
    }

    func load(orderID: String) async {
        do {
            order = try await orderService.fetchOrder(orderID: orderID)
        } catch {
            order = nil
        }
    }

    var statusText: String {
        guard let status = order?.status else { return "Unknown" }
        switch status {
        case .confirmed: return "Order Confirmed"
        case .preparing: return "Preparing Your Food"
        case .shipped: return "Order Shipped"
        case .outForDelivery: return "Out for Delivery"
        case .delivered: return "Delivered"
        }
    }
}
