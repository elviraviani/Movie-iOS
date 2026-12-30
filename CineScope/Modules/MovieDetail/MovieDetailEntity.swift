import Foundation

struct MovieDetail: Identifiable, Equatable, Sendable {
    let id: Int
    let title: String
    let tagline: String?
    let overview: String
    let posterURL: URL?
    let backdropURL: URL?
    let releaseDate: String
    let runtimeMinutes: Int?
    let voteAverage: Double
    let voteCount: Int
    let status: String?
    let originalLanguage: String
    let genres: [Genre]

    var metadataLine: String {
        var parts: [String] = []
        let year = String(releaseDate.prefix(4))
        if !year.isEmpty { parts.append(year) }
        if let runtimeMinutes, runtimeMinutes > 0 { parts.append("\(runtimeMinutes) min") }
        if !originalLanguage.isEmpty { parts.append(originalLanguage) }
        if let status, !status.isEmpty { parts.append(status) }
        return parts.joined(separator: " • ")
    }
}

struct Review: Identifiable, Equatable, Sendable {
    let id: String
    let author: String
    let username: String
    let avatarURL: URL?
    let rating: Double?
    let content: String
    let createdAt: String

    var formattedDate: String {
        String(createdAt.prefix(10))
    }
}

struct ReviewPage: Equatable, Sendable {
    let page: Int
    let totalPages: Int
    let reviews: [Review]
}

struct MovieVideo: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let key: String
    let site: String
    let type: String
    let official: Bool
}

// MARK: - DTOs

struct MovieDetailDTO: Decodable, Sendable {
    let id: Int
    let title: String?
    let tagline: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let runtime: Int?
    let voteAverage: Double?
    let voteCount: Int?
    let status: String?
    let originalLanguage: String?
    let genres: [GenreDTO]?

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case tagline
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case runtime
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case status
        case originalLanguage = "original_language"
        case genres
    }

    func toEntity(imageBaseURL: String) -> MovieDetail {
        let cleanedTitle = title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let cleanedTagline = tagline?.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedStatus = status?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedRuntime = (runtime ?? 0) > 0 ? runtime : nil

        return MovieDetail(
            id: id,
            title: cleanedTitle.isEmpty ? "Untitled" : cleanedTitle,
            tagline: (cleanedTagline?.isEmpty == false) ? cleanedTagline : nil,
            overview: overview?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            posterURL: TmdbImageURL.poster(posterPath, baseURL: imageBaseURL),
            backdropURL: TmdbImageURL.backdrop(backdropPath, baseURL: imageBaseURL),
            releaseDate: releaseDate?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            runtimeMinutes: normalizedRuntime,
            voteAverage: voteAverage ?? 0.0,
            voteCount: voteCount ?? 0,
            status: (cleanedStatus?.isEmpty == false) ? cleanedStatus : nil,
            originalLanguage: originalLanguage?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() ?? "",
            genres: (genres ?? []).map { $0.toEntity() }.filter { !$0.name.isEmpty }
        )
    }
}

struct ReviewListResponseDTO: Decodable, Sendable {
    let page: Int?
    let results: [ReviewDTO]?
    let totalPages: Int?

    private enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
    }
}

struct ReviewDTO: Decodable, Sendable {
    let id: String
    let author: String?
    let authorDetails: AuthorDetailsDTO?
    let content: String?
    let createdAt: String?

    private enum CodingKeys: String, CodingKey {
        case id
        case author
        case authorDetails = "author_details"
        case content
        case createdAt = "created_at"
    }

    func toEntity(imageBaseURL: String) -> Review {
        let detailsName = authorDetails?.name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let rawAuthor = author?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let displayAuthor = !detailsName.isEmpty ? detailsName : (!rawAuthor.isEmpty ? rawAuthor : "Anonymous")

        let detailsUsername = authorDetails?.username?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let handle = !detailsUsername.isEmpty ? detailsUsername : displayAuthor

        return Review(
            id: id,
            author: displayAuthor,
            username: handle,
            avatarURL: TmdbImageURL.avatar(authorDetails?.avatarPath, baseURL: imageBaseURL),
            rating: authorDetails?.rating,
            content: content?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            createdAt: createdAt?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        )
    }
}

struct AuthorDetailsDTO: Decodable, Sendable {
    let name: String?
    let username: String?
    let avatarPath: String?
    let rating: Double?

    private enum CodingKeys: String, CodingKey {
        case name
        case username
        case avatarPath = "avatar_path"
        case rating
    }
}

struct VideoListResponseDTO: Decodable, Sendable {
    let results: [VideoDTO]?
}

struct VideoDTO: Decodable, Sendable {
    let id: String
    let name: String?
    let key: String?
    let site: String?
    let type: String?
    let official: Bool?

    func toEntity() -> MovieVideo {
        MovieVideo(
            id: id,
            name: name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            key: key?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            site: site?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            type: type?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            official: official ?? false
        )
    }
}
