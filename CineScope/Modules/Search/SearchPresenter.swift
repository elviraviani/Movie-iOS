import Combine
import Foundation

@MainActor
final class SearchPresenter: ObservableObject, SearchPresenterProtocol, SearchInteractorOutputProtocol {
    @Published private(set) var state: SearchViewState = .idle
    @Published private(set) var query = ""

    private let interactor: SearchInteractorInputProtocol
    private let router: SearchRouterProtocol

    init(
        interactor: SearchInteractorInputProtocol,
        router: SearchRouterProtocol
    ) {
        self.interactor = interactor
        self.router = router
    }

    func search(query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        self.query = query

        guard !trimmedQuery.isEmpty else {
            state = .idle
            return
        }

        state = .loading
        interactor.searchMovies(query: trimmedQuery)
    }

    func didSelectMovie(_ movie: Movie) {
        router.navigateToDetail(movie: movie)
    }

    func didSearchMovies(_ movies: [Movie]) {
        state = movies.isEmpty ? .empty : .loaded(movies)
    }

    func didFailSearch(_ error: AppError) {
        state = .error(error)
    }
}
