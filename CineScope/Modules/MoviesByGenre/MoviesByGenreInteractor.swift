import Foundation

final class MoviesByGenreInteractor: MoviesByGenreInteractorInputProtocol {
    weak var output: MoviesByGenreInteractorOutputProtocol?
    private let service: TmdbServiceProtocol
    private var fetchTask: Task<Void, Never>?

    init(service: TmdbServiceProtocol) {
        self.service = service
    }

    deinit {
        fetchTask?.cancel()
    }

    func fetchMovies(genreId: Int, page: Int) {
        fetchTask?.cancel()
        fetchTask = Task { [weak self, service] in
            do {
                let moviePage = try await service.discoverMovies(genreId: genreId, page: page)
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    self?.output?.didFetchMovies(page: moviePage)
                }
            } catch {
                if error is CancellationError || Task.isCancelled { return }
                let mapped = ErrorMapper.map(error)
                await MainActor.run {
                    self?.output?.didFailToFetchMovies(error: mapped, forPage: page)
                }
            }
        }
    }
}
