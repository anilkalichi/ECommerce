import Foundation

struct Restaurant: Decodable {
    let id: String
    let name: String
    let cuisine: String
    let rating: Double
}

struct FoodItem: Decodable {
    let id: String
    let restaurantID: String
    let name: String
    let description: String
    let price: Double
}

struct CartItem {
    let item: FoodItem
    var quantity: Int
}

enum OrderStatus: String, CaseIterable, Decodable {
    case confirmed
    case preparing
    case shipped
    case outForDelivery
    case delivered
}

struct Order: Decodable {
    let id: String
    let items: [FoodItem]
    let totalAmount: Double
    var status: OrderStatus
    let createdAt: Date
}

struct PlaceOrderRequest: Encodable {
    let itemIDs: [String]
}

enum PaymentGateway: String, CaseIterable {
    case phonePe = "PhonePe"
    case googlePay = "Google Pay"
    case paytm = "Paytm"
    case bhimUPI = "BHIM UPI"
    case amazonPay = "Amazon Pay"

    var symbolName: String {
        switch self {
        case .phonePe: return "phone.fill"
        case .googlePay: return "g.circle.fill"
        case .paytm: return "wallet.pass.fill"
        case .bhimUPI: return "indianrupeesign.circle.fill"
        case .amazonPay: return "cart.circle.fill"
        }
    }
}

struct PaymentRequest: Encodable {
    let amount: Double
    let currency: String
    let gateway: String
}

struct PaymentResult: Decodable {
    let transactionID: String
    let status: String
}

enum APIError: Error {
    case invalidURL
    case decodingFailed
    case serverError(String)
    case paymentFailed(String)
}
