import SwiftUI
import UIKit

@MainActor
final class SearchRouter: SearchRouterProtocol {
    weak var viewController: UIViewController?
    private let service: TmdbServiceProtocol

    init(service: TmdbServiceProtocol) {
        self.service = service
    }

    static func build(service: TmdbServiceProtocol) -> UIViewController {
        let interactor = SearchInteractor(service: service)
        let router = SearchRouter(service: service)
        let presenter = SearchPresenter(interactor: interactor, router: router)
        interactor.output = presenter

        let view = SearchView(presenter: presenter)
        let hostingController = UIHostingController(rootView: view)
        hostingController.title = "Search"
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
