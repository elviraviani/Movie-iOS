import Foundation

struct TmdbConfig: Sendable {
    let baseURL: String
    let imageBaseURL: String
    let apiKey: String
    let accessToken: String

    var hasCredentials: Bool {
        !accessToken.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func fromBundle(_ bundle: Bundle = .main) -> TmdbConfig {
        let apiKey = sanitizedValue(from: bundle.object(forInfoDictionaryKey: "TMDB_API_KEY") as? String)
        let accessToken = sanitizedValue(from: bundle.object(forInfoDictionaryKey: "TMDB_ACCESS_TOKEN") as? String)
        return TmdbConfig(
            baseURL: "https://api.themoviedb.org/3",
            imageBaseURL: TmdbImageURL.defaultBaseURL,
            apiKey: apiKey,
            accessToken: accessToken
        )
    }

    private static func sanitizedValue(from raw: String?) -> String {
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        // Ignore unexpanded xcconfig placeholder tokens such as "$(TMDB_API_KEY)".
        if trimmed.hasPrefix("$(") && trimmed.hasSuffix(")") {
            return ""
        }
        return trimmed
    }
}
