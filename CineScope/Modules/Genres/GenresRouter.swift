import SwiftUI
import UIKit

@MainActor
final class GenresRouter: GenresRouterProtocol {
    weak var viewController: UIViewController?
    private let service: TmdbServiceProtocol

    init(service: TmdbServiceProtocol) {
        self.service = service
    }

    static func build(service: TmdbServiceProtocol) -> UIViewController {
        let interactor = GenresInteractor(service: service)
        let router = GenresRouter(service: service)
        let presenter = GenresPresenter(interactor: interactor, router: router)
        interactor.output = presenter

        let view = GenresView(presenter: presenter)
        let hostingController = UIHostingController(rootView: view)
        hostingController.title = "Movie Genres"
        hostingController.view.backgroundColor = UIColor(red: 13 / 255, green: 15 / 255, blue: 20 / 255, alpha: 1)
        router.viewController = hostingController
        return hostingController
    }

    func navigateToMovies(genre: Genre) {
        let moviesVC = MoviesByGenreRouter.build(genre: genre, service: service)
        viewController?.navigationController?.pushViewController(moviesVC, animated: true)
    }
}
