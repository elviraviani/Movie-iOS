import Foundation

enum MoviesListViewState: Equatable {
    case loading
    case loaded
    case empty
    case error(AppError)
}

@MainActor
protocol MoviesByGenrePresenterProtocol: AnyObject {
    var state: MoviesListViewState { get }
    var movies: [Movie] { get }
    var isLoadingMore: Bool { get }
    var appendError: AppError? { get }
    func viewDidLoad()
    func refresh()
    func retry()
    func loadNextPageIfNeeded(currentMovie: Movie)
    func retryLoadMore()
    func didSelectMovie(_ movie: Movie)
}

protocol MoviesByGenreInteractorInputProtocol: AnyObject {
    func fetchMovies(genreId: Int, page: Int)
}

@MainActor
protocol MoviesByGenreInteractorOutputProtocol: AnyObject {
    func didFetchMovies(page: MoviePage)
    func didFailToFetchMovies(error: AppError, forPage page: Int)
}

@MainActor
protocol MoviesByGenreRouterProtocol: AnyObject {
    func navigateToDetail(movie: Movie)
}
