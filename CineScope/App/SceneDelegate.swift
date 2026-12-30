import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let config = TmdbConfig.fromBundle()
        let service = TmdbService(config: config)
        let rootVC = HomeRouter.build(service: service)

        let navigationController = UINavigationController(rootViewController: rootVC)
        navigationController.navigationBar.prefersLargeTitles = false
        navigationController.overrideUserInterfaceStyle = .dark

        let window = UIWindow(windowScene: windowScene)
        window.overrideUserInterfaceStyle = .dark
        window.backgroundColor = UIColor(red: 13 / 255, green: 15 / 255, blue: 20 / 255, alpha: 1)
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
        self.window = window
    }
}
