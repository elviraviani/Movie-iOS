import Foundation

struct Movie: Identifiable, Equatable, Sendable {
    let id: Int
    let title: String
    let overview: String
    let posterURL: URL?
    let backdropURL: URL?
    let releaseDate: String
    let voteAverage: Double
    let voteCount: Int

    var releaseYear: String {
        let year = String(releaseDate.prefix(4))
        return year.isEmpty ? "TBA" : year
    }
}

struct MoviePage: Equatable, Sendable {
    let page: Int
    let totalPages: Int
    let movies: [Movie]
}

struct MovieListResponseDTO: Decodable, Sendable {
    let page: Int?
    let results: [MovieDTO]?
    let totalPages: Int?

    private enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
    }
}

struct MovieDTO: Decodable, Sendable {
    let id: Int
    let title: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double?
    let voteCount: Int?

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
    }

    func toEntity(imageBaseURL: String) -> Movie {
        let cleanedTitle = title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return Movie(
            id: id,
            title: cleanedTitle.isEmpty ? "Untitled" : cleanedTitle,
            overview: overview?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            posterURL: TmdbImageURL.poster(posterPath, baseURL: imageBaseURL),
            backdropURL: TmdbImageURL.backdrop(backdropPath, baseURL: imageBaseURL),
            releaseDate: releaseDate?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            voteAverage: voteAverage ?? 0.0,
            voteCount: voteCount ?? 0
        )
    }
}
