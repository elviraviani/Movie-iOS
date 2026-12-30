import Combine
import Foundation

@MainActor
final class HomePresenter: ObservableObject, HomePresenterProtocol, HomeInteractorOutputProtocol {
    @Published private(set) var state: HomeViewState = .loading

    private let interactor: HomeInteractorInputProtocol
    private let router: HomeRouterProtocol
    private var hasLoaded = false

    init(
        interactor: HomeInteractorInputProtocol,
        router: HomeRouterProtocol
    ) {
        self.interactor = interactor
        self.router = router
    }

    func viewDidLoad() {
        guard !hasLoaded else { return }
        hasLoaded = true
        state = .loading
        interactor.fetchHome()
    }

    func didSelectGenre(_ genre: Genre) {
        router.navigateToGenres()
    }

    func didSelectMovie(_ movie: Movie) {
        router.navigateToDetail(movie: movie)
    }

    func openSearch() {
        router.navigateToSearch()
    }

    func openAllGenres() {
        router.navigateToGenres()
    }

    func didFetchHome(genres: [Genre], movies: [Movie]) {
        state = .loaded(genres: genres, movies: movies)
    }

    func didFailToFetchHome(_ error: AppError) {
        state = .error(error)
    }
}
