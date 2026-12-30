import Foundation

struct Genre: Identifiable, Equatable, Sendable {
    let id: Int
    let name: String
}

struct GenreListResponseDTO: Decodable, Sendable {
    let genres: [GenreDTO]

    private enum CodingKeys: String, CodingKey {
        case genres
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        genres = try container.decodeIfPresent([GenreDTO].self, forKey: .genres) ?? []
    }
}

struct GenreDTO: Decodable, Sendable {
    let id: Int
    let name: String?

    func toEntity() -> Genre {
        Genre(
            id: id,
            name: name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        )
    }
}
