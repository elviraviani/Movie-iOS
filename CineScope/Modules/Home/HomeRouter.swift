import SwiftUI
import UIKit

@MainActor
final class HomeRouter: HomeRouterProtocol {
    weak var viewController: UIViewController?
    private let service: TmdbServiceProtocol

    init(service: TmdbServiceProtocol) {
        self.service = service
    }

    static func build(service: TmdbServiceProtocol) -> UIViewController {
        let interactor = HomeInteractor(service: service)
        let router = HomeRouter(service: service)
        let presenter = HomePresenter(interactor: interactor, router: router)
        interactor.output = presenter

        let view = HomeView(presenter: presenter)
        let hostingController = UIHostingController(rootView: view)
        hostingController.title = "Home"
        hostingController.view.backgroundColor = UIColor(red: 13 / 255, green: 15 / 255, blue: 20 / 255, alpha: 1)
        router.viewController = hostingController
        return hostingController
    }

    func navigateToGenres() {
        let genresVC = GenresRouter.build(service: service)
        viewController?.navigationController?.pushViewController(genresVC, animated: true)
    }

    func navigateToSearch() {
        let searchVC = SearchRouter.build(service: service)
        viewController?.navigationController?.pushViewController(searchVC, animated: true)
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
