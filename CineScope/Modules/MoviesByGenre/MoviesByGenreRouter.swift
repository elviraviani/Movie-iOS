import SwiftUI
import UIKit

@MainActor
final class MoviesByGenreRouter: MoviesByGenreRouterProtocol {
    weak var viewController: UIViewController?
    private let service: TmdbServiceProtocol

    init(service: TmdbServiceProtocol) {
        self.service = service
    }

    static func build(genre: Genre, service: TmdbServiceProtocol) -> UIViewController {
        let interactor = MoviesByGenreInteractor(service: service)
        let router = MoviesByGenreRouter(service: service)
        let presenter = MoviesByGenrePresenter(genre: genre, interactor: interactor, router: router)
        interactor.output = presenter

        let view = MoviesByGenreView(presenter: presenter)
        let hostingController = UIHostingController(rootView: view)
        hostingController.title = genre.name
        hostingController.view.backgroundColor = UIColor(red: 13 / 255, green: 15 / 255, blue: 20 / 255, alpha: 1)
        router.viewController = hostingController
        return hostingController
    }

    func navigateToDetail(movie: Movie) {
        let detailVC = MovieDetailRouter.build(
            movieId: movie.id,
            initialTitle: movie.title,
            service: service
        )
        viewController?.navigationController?.pushViewController(detailVC, animated: true)
    }
}
