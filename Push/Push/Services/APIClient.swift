import Foundation

protocol APIClientProtocol {
    func get<T: Decodable>(_ path: String, responseType: T.Type) async throws -> T
    func post<T: Decodable, U: Encodable>(_ path: String, body: U, responseType: T.Type) async throws -> T
}

final class APIClient: APIClientProtocol {
    private let baseURL: String

    init(baseURL: String = "https://api.foodie-express.example") {
        self.baseURL = baseURL
    }

    func get<T: Decodable>(_ path: String, responseType: T.Type) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw APIError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        try validate(response: response)
        return try decode(data, responseType: responseType)
    }

    func post<T: Decodable, U: Encodable>(_ path: String, body: U, responseType: T.Type) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)
        try validate(response: response)
        return try decode(data, responseType: responseType)
    }

    private func validate(response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else { return }
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError("HTTP \(httpResponse.statusCode)")
        }
    }

    private func decode<T: Decodable>(_ data: Data, responseType: T.Type) throws -> T {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode(responseType, from: data)
        } catch {
            throw APIError.decodingFailed
        }
    }
}
