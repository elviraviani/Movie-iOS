import Foundation

protocol TmdbServiceProtocol: Sendable {
    func fetchGenres() async throws -> [Genre]
    func discoverMovies(genreId: Int, page: Int) async throws -> MoviePage
    func fetchMovieDetail(movieId: Int) async throws -> MovieDetail
    func fetchMovieReviews(movieId: Int, page: Int) async throws -> ReviewPage
    func fetchMovieVideos(movieId: Int) async throws -> [MovieVideo]
    func searchMovies(query: String, page: Int) async throws -> MoviePage
}

final class TmdbService: TmdbServiceProtocol, Sendable {
    private let config: TmdbConfig
    private let client: NetworkClientProtocol

    init(
        config: TmdbConfig,
        client: NetworkClientProtocol = URLSessionNetworkClient()
    ) {
        self.config = config
        self.client = client
    }

    func fetchGenres() async throws -> [Genre] {
        let request = try TmdbEndpoint.genres().makeRequest(config: config)
        let response: GenreListResponseDTO = try await client.fetch(request)
        return response.genres
            .map { $0.toEntity() }
            .filter { !$0.name.isEmpty }
    }

    func discoverMovies(genreId: Int, page: Int) async throws -> MoviePage {
        let request = try TmdbEndpoint.discoverMovies(genreId: genreId, page: page).makeRequest(config: config)
        let response: MovieListResponseDTO = try await client.fetch(request)
        return MoviePage(
            page: response.page ?? page,
            totalPages: min(max(response.totalPages ?? 1, 1), 500),
            movies: (response.results ?? []).map { $0.toEntity(imageBaseURL: config.imageBaseURL) }
        )
    }

    func fetchMovieDetail(movieId: Int) async throws -> MovieDetail {
        let request = try TmdbEndpoint.movieDetail(movieId: movieId).makeRequest(config: config)
        let response: MovieDetailDTO = try await client.fetch(request)
        return response.toEntity(imageBaseURL: config.imageBaseURL)
    }

    func fetchMovieReviews(movieId: Int, page: Int) async throws -> ReviewPage {
        let request = try TmdbEndpoint.movieReviews(movieId: movieId, page: page).makeRequest(config: config)
        let response: ReviewListResponseDTO = try await client.fetch(request)
        return ReviewPage(
            page: response.page ?? page,
            totalPages: max(response.totalPages ?? 1, 1),
            reviews: (response.results ?? []).map { $0.toEntity(imageBaseURL: config.imageBaseURL) }
        )
    }

    func fetchMovieVideos(movieId: Int) async throws -> [MovieVideo] {
        let request = try TmdbEndpoint.movieVideos(movieId: movieId).makeRequest(config: config)
        let response: VideoListResponseDTO = try await client.fetch(request)
        return (response.results ?? []).map { $0.toEntity() }
    }

    func searchMovies(query: String, page: Int) async throws -> MoviePage {
        let request = try TmdbEndpoint.searchMovies(query: query, page: page).makeRequest(config: config)
        let response: MovieListResponseDTO = try await client.fetch(request)
        return MoviePage(
            page: response.page ?? page,
            totalPages: min(max(response.totalPages ?? 1, 1), 500),
            movies: (response.results ?? []).map { $0.toEntity(imageBaseURL: config.imageBaseURL) }
        )
    }
}
