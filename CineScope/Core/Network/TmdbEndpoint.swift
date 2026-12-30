import Foundation

enum TmdbEndpoint: Equatable, Sendable {
    case genres(language: String = "en-US")
    case discoverMovies(genreId: Int, page: Int, sortBy: String = "popularity.desc", language: String = "en-US")
    case movieDetail(movieId: Int, language: String = "en-US")
    case movieReviews(movieId: Int, page: Int, language: String = "en-US")
    case movieVideos(movieId: Int, language: String = "en-US")
    case searchMovies(query: String, page: Int, language: String = "en-US")

    private var path: String {
        switch self {
        case .genres:
            return "/genre/movie/list"
        case .discoverMovies:
            return "/discover/movie"
        case .movieDetail(let movieId, _):
            return "/movie/\(movieId)"
        case .movieReviews(let movieId, _, _):
            return "/movie/\(movieId)/reviews"
        case .movieVideos(let movieId, _):
            return "/movie/\(movieId)/videos"
        case .searchMovies:
            return "/search/movie"
        }
    }

    private var queryItems: [URLQueryItem] {
        switch self {
        case .genres(let language):
            return [URLQueryItem(name: "language", value: language)]
        case .discoverMovies(let genreId, let page, let sortBy, let language):
            return [
                URLQueryItem(name: "with_genres", value: String(genreId)),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "sort_by", value: sortBy),
                URLQueryItem(name: "language", value: language)
            ]
        case .movieDetail(_, let language):
            return [URLQueryItem(name: "language", value: language)]
        case .movieReviews(_, let page, let language):
            return [
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "language", value: language)
            ]
        case .movieVideos(_, let language):
            return [URLQueryItem(name: "language", value: language)]
        case .searchMovies(let query, let page, let language):
            return [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "language", value: language)
            ]
        }
    }

    func makeRequest(config: TmdbConfig) throws -> URLRequest {
        guard config.hasCredentials else {
            throw AppError.missingApiKey
        }

        let normalizedBase = config.baseURL.hasSuffix("/") ? String(config.baseURL.dropLast()) : config.baseURL
        guard var components = URLComponents(string: "\(normalizedBase)\(path)") else {
            throw AppError.invalidURL
        }

        var items = queryItems
        let accessToken = config.accessToken.trimmingCharacters(in: .whitespacesAndNewlines)
        let apiKey = config.apiKey.trimmingCharacters(in: .whitespacesAndNewlines)

        if accessToken.isEmpty {
            items.append(URLQueryItem(name: "api_key", value: apiKey))
        }
        components.queryItems = items

        guard let url = components.url else {
            throw AppError.invalidURL
        }

        var request = URLRequest(url: url, timeoutInterval: 20)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if !accessToken.isEmpty {
            request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        }
        return request
    }
}
