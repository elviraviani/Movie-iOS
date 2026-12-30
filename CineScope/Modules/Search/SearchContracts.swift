import Foundation

enum SearchViewState: Equatable {
    case idle
    case loading
    case loaded([Movie])
    case empty
    case error(AppError)
}

@MainActor
protocol SearchPresenterProtocol: AnyObject {
    var state: SearchViewState { get }
    var query: String { get }
    func search(query: String)
    func didSelectMovie(_ movie: Movie)
}

protocol SearchInteractorInputProtocol: AnyObject {
    func searchMovies(query: String)
}

@MainActor
protocol SearchInteractorOutputProtocol: AnyObject {
    func didSearchMovies(_ movies: [Movie])
    func didFailSearch(_ error: AppError)
}

@MainActor
protocol SearchRouterProtocol: AnyObject {
    func navigateToDetail(movie: Movie)
}
