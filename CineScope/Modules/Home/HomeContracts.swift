import Foundation

enum HomeViewState: Equatable {
    case loading
    case loaded(genres: [Genre], movies: [Movie])
    case error(AppError)
}

@MainActor
protocol HomePresenterProtocol: AnyObject {
    var state: HomeViewState { get }
    func viewDidLoad()
    func didSelectGenre(_ genre: Genre)
    func didSelectMovie(_ movie: Movie)
    func openSearch()
    func openAllGenres()
}

protocol HomeInteractorInputProtocol: AnyObject {
    func fetchHome()
}

@MainActor
protocol HomeInteractorOutputProtocol: AnyObject {
    func didFetchHome(genres: [Genre], movies: [Movie])
    func didFailToFetchHome(_ error: AppError)
}

@MainActor
protocol HomeRouterProtocol: AnyObject {
    func navigateToGenres()
    func navigateToSearch()
    func navigateToDetail(movie: Movie)
}
