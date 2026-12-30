import Foundation

enum TmdbImageURL {
    static let defaultBaseURL = "https://image.tmdb.org/t/p/"

    private static let posterSize = "w500"
    private static let backdropSize = "w780"
    private static let avatarSize = "w185"

    static func poster(_ path: String?, baseURL: String = defaultBaseURL) -> URL? {
        buildURL(baseURL: baseURL, size: posterSize, path: path)
    }

    static func backdrop(_ path: String?, baseURL: String = defaultBaseURL) -> URL? {
        buildURL(baseURL: baseURL, size: backdropSize, path: path)
    }

    /// TMDB review avatar paths can be relative (`/abc.jpg`) or external URLs prefixed
    /// with a leading slash (`/https://secure.gravatar.com/...`).
    static func avatar(_ path: String?, baseURL: String = defaultBaseURL) -> URL? {
        let cleaned = path?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !cleaned.isEmpty else { return nil }

        let externalCandidate = cleaned.hasPrefix("/") ? String(cleaned.dropFirst()) : cleaned
        if externalCandidate.hasPrefix("http://") || externalCandidate.hasPrefix("https://") {
            return URL(string: externalCandidate)
        }
        return buildURL(baseURL: baseURL, size: avatarSize, path: cleaned)
    }

    private static func buildURL(baseURL: String, size: String, path: String?) -> URL? {
        let cleaned = path?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !cleaned.isEmpty else { return nil }

        let normalizedBase = baseURL.hasSuffix("/") ? String(baseURL.dropLast()) : baseURL
        let normalizedPath = cleaned.hasPrefix("/") ? cleaned : "/\(cleaned)"
        return URL(string: "\(normalizedBase)/\(size)\(normalizedPath)")
    }
}
