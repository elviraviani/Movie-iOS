import Combine
import Foundation

@MainActor
final class GenresPresenter: ObservableObject, GenresPresenterProtocol, GenresInteractorOutputProtocol {
    @Published private(set) var state: GenresViewState = .loading

    private let interactor: GenresInteractorInputProtocol
    private let router: GenresRouterProtocol
    private var hasLoaded = false

    init(
        interactor: GenresInteractorInputProtocol,
        router: GenresRouterProtocol
    ) {
        self.interactor = interactor
        self.router = router
    }

    func viewDidLoad() {
        guard !hasLoaded else { return }
        hasLoaded = true
        loadGenres()
    }

    func retry() {
        loadGenres()
    }

    func didSelectGenre(_ genre: Genre) {
        router.navigateToMovies(genre: genre)
    }

    private func loadGenres() {
        state = .loading
        interactor.fetchGenres()
    }

    // MARK: - GenresInteractorOutputProtocol

    func didFetchGenres(_ genres: [Genre]) {
        state = genres.isEmpty ? .empty : .loaded(genres)
    }

    func didFailToFetchGenres(_ error: AppError) {
        state = .error(error)
    }
}
