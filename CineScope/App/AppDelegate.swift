import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        configureNavigationBarAppearance()
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    private func configureNavigationBarAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 13 / 255, green: 15 / 255, blue: 20 / 255, alpha: 1)
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor(red: 243 / 255, green: 245 / 255, blue: 248 / 255, alpha: 1)
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor(red: 243 / 255, green: 245 / 255, blue: 248 / 255, alpha: 1)
        ]
        appearance.shadowColor = .clear

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().tintColor = UIColor(red: 243 / 255, green: 245 / 255, blue: 248 / 255, alpha: 1)
    }
}
