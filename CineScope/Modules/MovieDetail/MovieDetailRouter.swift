import SwiftUI
import UIKit

@MainActor
final class MovieDetailRouter: MovieDetailRouterProtocol {
    weak var viewController: UIViewController?

    static func build(
        movieId: Int,
        initialTitle: String,
        service: TmdbServiceProtocol
    ) -> UIViewController {
        let interactor = MovieDetailInteractor(service: service)
        let router = MovieDetailRouter()
        let presenter = MovieDetailPresenter(movieId: movieId, interactor: interactor, router: router)
        interactor.output = presenter

        let view = MovieDetailView(presenter: presenter, initialTitle: initialTitle)
        let hostingController = UIHostingController(rootView: view)
        hostingController.title = initialTitle
        hostingController.view.backgroundColor = UIColor(red: 13 / 255, green: 15 / 255, blue: 20 / 255, alpha: 1)
        router.viewController = hostingController
        return hostingController
    }

    func navigateBack() {
        viewController?.navigationController?.popViewController(animated: true)
    }
}
