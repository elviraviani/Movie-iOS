import Foundation

final class SearchInteractor: SearchInteractorInputProtocol {
    weak var output: SearchInteractorOutputProtocol?
    private let service: TmdbServiceProtocol
    private var searchTask: Task<Void, Never>?

    init(service: TmdbServiceProtocol) {
        self.service = service
    }

    deinit {
        searchTask?.cancel()
    }

    func searchMovies(query: String) {
        searchTask?.cancel()
        searchTask = Task { [weak self, service] in
            do {
                let page = try await service.searchMovies(query: query, page: 1)
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    self?.output?.didSearchMovies(page.movies)
                }
            } catch {
                if error is CancellationError || Task.isCancelled { return }
                await MainActor.run {
                    self?.output?.didFailSearch(ErrorMapper.map(error))
                }
            }
        }
    }
}
