import Foundation

enum AppError: Error, Equatable, Sendable {
    case missingApiKey
    case invalidURL
    case noInternet
    case timeout
    case unauthorized
    case notFound
    case serverError(Int)
    case decodingError
    case unknown(String?)

    var title: String? {
        switch self {
        case .missingApiKey:
            return "TMDB API Key Required"
        default:
            return nil
        }
    }

    var message: String {
        switch self {
        case .missingApiKey:
            return "Copy Config/Secrets.xcconfig.example to Config/Secrets.xcconfig, fill in TMDB_API_KEY (or TMDB_ACCESS_TOKEN), then rebuild in Xcode."
        case .invalidURL:
            return "Invalid request URL. Please try again."
        case .noInternet:
            return "No internet connection. Please check your network and try again."
        case .timeout:
            return "Request timed out. Please try again."
        case .unauthorized:
            return "Invalid or unauthorized TMDB API key. Please check your Config/Secrets.xcconfig file."
        case .notFound:
            return "Requested movie data was not found."
        case .serverError(let code):
            return "TMDB server error (\(code)). Please try again later."
        case .decodingError:
            return "Failed to parse movie data from TMDB."
        case .unknown(let detail):
            if let detail, !detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                return detail
            }
            return "Something went wrong. Please try again."
        }
    }

    var iconName: String {
        switch self {
        case .missingApiKey, .unauthorized:
            return "key"
        case .noInternet, .timeout:
            return "wifi.slash"
        default:
            return "exclamationmark.triangle"
        }
    }
}

enum ErrorMapper {
    static func map(_ error: Error) -> AppError {
        if let appError = error as? AppError {
            return appError
        }
        if error is DecodingError {
            return .decodingError
        }
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
                return .noInternet
            case .timedOut:
                return .timeout
            default:
                return .unknown(urlError.localizedDescription)
            }
        }
        return .unknown(error.localizedDescription)
    }

    static func mapHTTPStatus(_ statusCode: Int) -> AppError {
        switch statusCode {
        case 401, 403:
            return .unauthorized
        case 404:
            return .notFound
        case 500...599:
            return .serverError(statusCode)
        default:
            return .unknown("Unexpected HTTP status (\(statusCode)).")
        }
    }
}
