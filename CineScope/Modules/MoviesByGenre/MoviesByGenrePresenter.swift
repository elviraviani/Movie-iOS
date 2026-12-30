import Combine
import Foundation

@MainActor
final class MoviesByGenrePresenter: ObservableObject, MoviesByGenrePresenterProtocol, MoviesByGenreInteractorOutputProtocol {
    @Published private(set) var state: MoviesListViewState = .loading
    @Published private(set) var movies: [Movie] = []
    @Published private(set) var isLoadingMore: Bool = false
    @Published private(set) var appendError: AppError?

    private let genre: Genre
    private let interactor: MoviesByGenreInteractorInputProtocol
    private let router: MoviesByGenreRouterProtocol

    private var hasLoaded = false
    private var currentPage = 0
    private var totalPages = 1
    private var seenMovieIds = Set<Int>()
    private var canLoadMore: Bool { currentPage < totalPages }

    init(
        genre: Genre,
        interactor: MoviesByGenreInteractorInputProtocol,
        router: MoviesByGenreRouterProtocol
    ) {
        self.genre = genre
        self.interactor = interactor
        self.router = router
    }

    func viewDidLoad() {
        guard !hasLoaded else { return }
        hasLoaded = true
        loadFirstPage()
    }

    func refresh() {
        loadFirstPage(showFullScreenLoading: movies.isEmpty)
    }

    func retry() {
        loadFirstPage(showFullScreenLoading: true)
    }

    func loadNextPageIfNeeded(currentMovie: Movie) {
        guard state == .loaded, !isLoadingMore, appendError == nil, canLoadMore else { return }
        let thresholdIndex = max(movies.count - 4, 0)
        guard let index = movies.firstIndex(where: { $0.id == currentMovie.id }), index >= thresholdIndex else {
            return
        }
        loadNextPage()
    }

    func retryLoadMore() {
        guard !isLoadingMore, canLoadMore else { return }
        loadNextPage()
    }

    func didSelectMovie(_ movie: Movie) {
        router.navigateToDetail(movie: movie)
    }

    private func loadFirstPage(showFullScreenLoading: Bool = true) {
        currentPage = 0
        totalPages = 1
        appendError = nil
        isLoadingMore = false
        if showFullScreenLoading {
            state = .loading
            movies = []
            seenMovieIds.removeAll()
        }
        interactor.fetchMovies(genreId: genre.id, page: 1)
    }

    private func loadNextPage() {
        isLoadingMore = true
        appendError = nil
        interactor.fetchMovies(genreId: genre.id, page: currentPage + 1)
    }

    // MARK: - MoviesByGenreInteractorOutputProtocol

    func didFetchMovies(page: MoviePage) {
        isLoadingMore = false
        appendError = nil

        if page.page == 1 {
            movies = []
            seenMovieIds.removeAll()
        }

        let uniqueNew = page.movies.filter { seenMovieIds.insert($0.id).inserted }
        movies.append(contentsOf: uniqueNew)
        currentPage = page.page
        totalPages = page.movies.isEmpty ? page.page : min(max(page.totalPages, 1), 500)

        state = movies.isEmpty ? .empty : .loaded
    }

    func didFailToFetchMovies(error: AppError, forPage page: Int) {
        isLoadingMore = false
        if page == 1 && movies.isEmpty {
            state = .error(error)
        } else {
            appendError = error
        }
    }
}
