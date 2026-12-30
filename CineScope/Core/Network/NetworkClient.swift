import Foundation

protocol NetworkClientProtocol: Sendable {
    func fetch<T: Decodable>(_ request: URLRequest) async throws -> T
}

final class URLSessionNetworkClient: NetworkClientProtocol, Sendable {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    func fetch<T: Decodable>(_ request: URLRequest) async throws -> T {
        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw AppError.unknown("Invalid server response.")
            }
            guard (200...299).contains(httpResponse.statusCode) else {
                throw ErrorMapper.mapHTTPStatus(httpResponse.statusCode)
            }
            return try decoder.decode(T.self, from: data)
        } catch {
            if Task.isCancelled {
                throw CancellationError()
            }
            throw ErrorMapper.map(error)
        }
    }
}
