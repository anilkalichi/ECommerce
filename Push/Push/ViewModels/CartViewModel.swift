import Foundation

@MainActor
final class CartViewModel {
    private let orderService: OrderServiceProtocol
    private let paymentService: PaymentServiceProtocol

    var selectedGateway: PaymentGateway = .phonePe

    init(orderService: OrderServiceProtocol, paymentService: PaymentServiceProtocol) {
        self.orderService = orderService
        self.paymentService = paymentService
    }

    convenience init() {
        self.init(orderService: OrderService(), paymentService: PaymentService())
    }

    var cartItems: [CartItem] {
        CartService.shared.items
    }

    var totalAmount: Double {
        CartService.shared.totalAmount
    }

    var totalText: String {
        String(format: "$%.2f", totalAmount)
    }

    var gateways: [PaymentGateway] {
        PaymentGateway.allCases
    }

    func upiPaymentURL() -> URL? {
        guard totalAmount > 0 else { return nil }
        let orderReference = "ORD-\(Int(Date().timeIntervalSince1970))"
        return paymentService.makeUPIPaymentURL(amount: totalAmount, gateway: selectedGateway, orderID: orderReference)
    }

    func placeOrder() async throws -> Order {
        guard !CartService.shared.itemIDs.isEmpty else {
            throw APIError.serverError("Cart is empty")
        }

        let paymentResult = try await paymentService.processPayment(amount: totalAmount, gateway: selectedGateway)
        guard paymentResult.status.lowercased() == "success" else {
            throw APIError.paymentFailed("Payment not successful")
        }

        let order = try await orderService.placeOrder(itemIDs: CartService.shared.itemIDs)
        CartService.shared.clear()
        return order
    }
}
