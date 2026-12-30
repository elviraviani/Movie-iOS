import Foundation

final class HomeInteractor: HomeInteractorInputProtocol {
    weak var output: HomeInteractorOutputProtocol?
    private let service: TmdbServiceProtocol
    private var fetchTask: Task<Void, Never>?

    init(service: TmdbServiceProtocol) {
        self.service = service
    }

    deinit {
        fetchTask?.cancel()
    }

    func fetchHome() {
        fetchTask?.cancel()
        fetchTask = Task { [weak self, service] in
            do {
                async let genres = service.fetchGenres()
                async let movies = service.discoverMovies(genreId: 28, page: 1)
                let (loadedGenres, loadedMovies) = try await (genres, movies)

                guard !Task.isCancelled else { return }
                await MainActor.run {
                    self?.output?.didFetchHome(
                        genres: loadedGenres,
                        movies: loadedMovies.movies
                    )
                }
            } catch {
                if error is CancellationError || Task.isCancelled { return }
                await MainActor.run {
                    self?.output?.didFailToFetchHome(ErrorMapper.map(error))
                }
            }
        }
    }
}
