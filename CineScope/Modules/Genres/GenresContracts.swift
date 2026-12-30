import Foundation

enum GenresViewState: Equatable {
    case loading
    case loaded([Genre])
    case empty
    case error(AppError)
}

@MainActor
protocol GenresPresenterProtocol: AnyObject {
    var state: GenresViewState { get }
    func viewDidLoad()
    func retry()
    func didSelectGenre(_ genre: Genre)
}

protocol GenresInteractorInputProtocol: AnyObject {
    func fetchGenres()
}

@MainActor
protocol GenresInteractorOutputProtocol: AnyObject {
    func didFetchGenres(_ genres: [Genre])
    func didFailToFetchGenres(_ error: AppError)
}

@MainActor
protocol GenresRouterProtocol: AnyObject {
    func navigateToMovies(genre: Genre)
}
