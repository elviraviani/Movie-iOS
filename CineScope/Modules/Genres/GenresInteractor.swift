import Foundation

final class GenresInteractor: GenresInteractorInputProtocol {
    weak var output: GenresInteractorOutputProtocol?
    private let service: TmdbServiceProtocol
    private var fetchTask: Task<Void, Never>?

    init(service: TmdbServiceProtocol) {
        self.service = service
    }

    deinit {
        fetchTask?.cancel()
    }

    func fetchGenres() {
        fetchTask?.cancel()
        fetchTask = Task { [weak self, service] in
            do {
                let genres = try await service.fetchGenres()
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    self?.output?.didFetchGenres(genres)
                }
            } catch {
                if error is CancellationError || Task.isCancelled { return }
                let mapped = ErrorMapper.map(error)
                await MainActor.run {
                    self?.output?.didFailToFetchGenres(mapped)
                }
            }
        }
    }
}
